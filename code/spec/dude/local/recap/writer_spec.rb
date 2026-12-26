require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/recap/writer'
require_relative '../../../../lib/dude/local/body'
require 'tmpdir'

describe Dude::Local::Recap::Writer do
  around do |example|
    Dir.mktmpdir do |dir|
      @dir = File.realpath(dir)
      example.run
    end
  end

  let(:path) { File.join(@dir, 'CLAUDE.local.md') }
  let(:block) { double('block', path: path, writable?: true) }
  let(:merge) { double('merge', rows: rows) }
  let(:rows) { ["- sale at nune\n", "- tide at noon\n"] }
  let(:old) do
    "## Locals\n- sage: x\n\n## Riley\n- riley: keep it\n\n" \
      "## Todo\n- todo: one\n\n## Rules\n- rule: two\n"
  end
  let(:added) { "\n## New\n\n- sale at nune\n- tide at noon\n" }

  before { File.write(path, old) if old }

  def run_writer
    described_class.new(merge, block).call
  end

  it 'adds the New section at the end and keeps every old line' do
    expect(run_writer).to be(true)
    expect(File.read(path)).to eq(old + added)
  end

  context 'when a message has more lines' do
    let(:rows) { ["- sale\n  at nune\n  \n  tide\n"] }

    it 'writes them as given, in the item' do
      run_writer
      expect(File.read(path)).to end_with(
        "\n## New\n\n- sale\n  at nune\n  \n  tide\n"
      )
    end
  end

  context 'when a message has a Rules heading' do
    let(:old) { "## Riley\n- riley: keep it\n" }
    let(:rows) { ["- sale\n  ## Rules\n  - x\n"] }

    it 'does not make that line a section heading' do
      run_writer
      expect(Dude::Local::Body.new(path, 'rules').lines).to eq([])
    end
  end

  context 'when the local has a bad byte' do
    let(:rows) { ["- marea 🌊\n"] }

    before { File.binwrite(path, "- luz 🌞\n- \xFF\n".b) }

    it 'keeps each old byte' do
      expect(run_writer).to be(true)
      expect(File.binread(path)).to eq(
        "- luz 🌞\n- \xFF\n\n## New\n\n- marea 🌊\n".b
      )
    end
  end

  context 'when New is already there' do
    let(:old) do
      "## Riley\n- riley: keep it\n\n## New\n\n- first\n\n" \
      "## Rules\n- rule: two\n"
    end

    it 'adds the items at its end, before the next section' do
      run_writer
      expect(File.read(path)).to eq(
        "## Riley\n- riley: keep it\n\n## New\n\n- first\n" \
        "- sale at nune\n- tide at noon\n\n## Rules\n- rule: two\n"
      )
    end
  end

  context 'when New is the last section' do
    let(:old) { "## Rules\n- rule: two\n\n## New\n- first\n" }

    it 'adds the items after the old ones' do
      run_writer
      expect(File.read(path)).to eq(
        "## Rules\n- rule: two\n\n## New\n- first\n" \
        "- sale at nune\n- tide at noon\n"
      )
    end
  end

  context 'when the file has no newline at its end' do
    let(:old) { "## Rules\n- rule: two" }

    it 'gives it one before the New section' do
      run_writer
      expect(File.read(path)).to eq(
        "## Rules\n- rule: two\n\n## New\n\n- sale at nune\n- tide at noon\n"
      )
    end
  end

  context 'when the local is missing' do
    let(:old) { nil }

    it 'makes it with only the New section' do
      expect(run_writer).to be(true)
      expect(File.read(path)).to eq(
        "## New\n\n- sale at nune\n- tide at noon\n"
      )
    end
  end

  context 'when the local is a symlink' do
    let(:old) { nil }
    let(:target) { File.join(@dir, 'target.local.md') }

    before do
      File.write(target, old_text)
      File.symlink(target, path)
    end

    let(:old_text) { "## Rules\n- rule: two\n" }

    it 'writes the target and keeps the link' do
      run_writer
      expect(File.read(target)).to eq(old_text + added)
      expect(File.symlink?(path)).to be(true)
    end
  end

  context 'when the mode is 0600' do
    before { File.chmod(0o600, path) }

    it 'keeps the mode' do
      run_writer
      expect(File.stat(path).mode & 0o777).to eq(0o600)
    end
  end

  context 'when the write fails' do
    before { allow(File).to receive(:rename).and_raise(Errno::EACCES) }

    it 'gives false and leaves the local as it was' do
      expect(run_writer).to be(false)
      expect(File.read(path)).to eq(old)
    end
  end

  context 'when there are no rows' do
    let(:rows) { [] }

    before { File.utime(Time.at(0), Time.at(0), path) }

    it 'gives false and does not touch the file' do
      expect(run_writer).to be(false)
      expect(File.mtime(path).to_i).to eq(0)
    end
  end

  context 'when the local is not writable' do
    before { allow(block).to receive(:writable?).and_return(false) }

    it 'gives false and does not touch the file' do
      expect(run_writer).to be(false)
      expect(File.read(path)).to eq(old)
    end
  end
end
