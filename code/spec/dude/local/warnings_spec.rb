require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/warnings'
require 'fileutils'
require 'json'
require 'tmpdir'

describe Dude::Local::Warnings do
  around do |example|
    Dir.mktmpdir do |dir|
      @tmp = File.realpath(dir)
      example.run
    end
  end

  let(:tmp) { @tmp }
  let(:claude) { "#{tmp}/.claude" }
  let(:cwd) { "#{tmp}/silo" }
  before { allow(Dir).to receive(:home).and_return(tmp) }
  let(:own) { "#{cwd}/CLAUDE.local.md" }
  let(:name) { 'silo' }
  let(:input) { { 'session_id' => 'sid', 'cwd' => cwd } }

  def write(path, text)
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, text)
  end

  def warnings
    described_class.new(input, claude).call
  end

  before do
    FileUtils.mkdir_p(cwd)
    write(
      "#{claude}/sessions/1.json",
      JSON.generate('sessionId' => 'sid', 'name' => name)
    )
    write(own, "a ruling\n")
  end

  it 'is silent when the locals are clean' do
    expect(warnings).to eq([])
  end

  context 'when the fork parent has no local and is not the home' do
    let(:name) { 'elle ⑂ local' }

    it 'is silent without a parent local to read' do
      expect(warnings).to eq([])
    end
  end

  context 'when a fork has no index row' do
    let(:name) { 'silo ⑂ zim' }

    it 'names the parent local line one' do
      expect(warnings).to eq(["local: no index row for zim #{own}:1"])
    end
  end

  context 'when a fork has an index row of plain words' do
    let(:name) { 'silo ⑂ zim' }

    before { write(own, "# Locals\n\n- zim: Zim work goes here.\n") }

    it 'names the fork as having no index row' do
      expect(warnings).to eq(["local: no index row for zim #{own}:1"])
    end
  end

  context 'when a fork has an index row' do
    let(:name) { 'silo ⑂ zim' }

    before { write(own, "# Locals\n\n- zim: zim/CLAUDE.local.md\n") }

    it 'is silent' do
      expect(warnings).to eq([])
    end

    context 'when the row has the full fork name' do
      before { write(own, "# Locals\n\n- silo ⑂ zim: zim/CLAUDE.local.md\n") }

      it 'is silent' do
        expect(warnings).to eq([])
      end
    end
  end

  context 'when locals.json names another path for the session' do
    before do
      write(
        "#{claude}/locals.json",
        JSON.generate('silo' => "#{tmp}/elsewhere/CLAUDE.local.md")
      )
    end

    it 'names the registry' do
      expect(warnings).to eq(
        ["local: locals.json differs #{claude}/locals.json:1"]
      )
    end
  end

  context 'when locals.json is not readable' do
    before do
      write("#{claude}/locals.json", JSON.generate('silo' => 'elsewhere'))
      File.chmod(0o000, "#{claude}/locals.json")
    end

    it 'is silent and does not raise' do
      expect(warnings).to eq([])
    end
  end

  context 'when locals.json is an array' do
    before { write("#{claude}/locals.json", '[]') }

    it 'is silent and does not raise' do
      expect(warnings).to eq([])
    end
  end
end
