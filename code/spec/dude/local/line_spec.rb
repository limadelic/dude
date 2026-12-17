require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/line'
require 'fileutils'
require 'json'
require 'tmpdir'

describe Dude::Local::Line do
  around do |example|
    Dir.mktmpdir do |dir|
      @tmp = File.realpath(dir)
      example.run
    end
  end

  let(:tmp) { @tmp }
  let(:claude) { "#{tmp}/.claude" }
  let(:cwd) { "#{tmp}/dev" }
  before { allow(Dir).to receive(:home).and_return(tmp) }
  let(:input) { { 'session_id' => 'sid', 'cwd' => cwd } }
  let(:rule) {
    'Write each ruling of the human there as one line, ' \
      '"- <key>: <clean words>": no date, no swearing, the meaning kept.'
  }

  def write(path, text)
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, text)
  end

  def session(name)
    FileUtils.mkdir_p(cwd)
    write(
      "#{claude}/sessions/1.json",
      JSON.generate('sessionId' => 'sid', 'name' => name)
    )
  end

  def line
    described_class.new(input, claude).call
  end

  context 'when the own local has keyed rulings' do
    before do
      session('silo')
      write(
        "#{cwd}/CLAUDE.local.md",
        "Riley: x\n- dude local: Y\n- rulings: X\n"
      )
    end

    it 'prints the keys in one line right after the block' do
      expect(line.split("\n")[1]).to eq("keys: dude local, rulings")
    end
  end

  context 'when the own local is the cwd root local' do
    before do
      session('silo')
      write("#{cwd}/CLAUDE.local.md", "rules\n")
    end

    it 'prints only the block' do
      expect(line).to eq("Your local: #{cwd}/CLAUDE.local.md. #{rule}")
    end
  end

  context 'when the own local is an idol local under the cwd' do
    before do
      session('pimp')
      write("#{cwd}/.claude/silos/pimp/CLAUDE.local.md", "pimp rules\n")
    end

    it 'prints the block, then the content of the own local' do
      expect(line).to eq(
        "Your local: #{cwd}/.claude/silos/pimp/CLAUDE.local.md. " \
        "#{rule}\npimp rules\n"
      )
    end
  end

  context 'when the cwd is missing' do
    let(:cwd) { "#{tmp}/gone" }

    before do
      write(
        "#{claude}/sessions/1.json",
        JSON.generate('sessionId' => 'sid', 'name' => 'silo')
      )
    end

    it 'prints nothing' do
      expect(line).to eq('')
    end
  end

  context 'when the session has no name and no local' do
    before { FileUtils.mkdir_p(cwd) }

    it 'prints nothing' do
      expect(line).to eq('')
    end
  end

  context 'when the own local is missing' do
    before { session('pimp') }

    it 'prints only the missing line' do
      expect(line).to eq("No local for pimp: ask silo to add your row.")
    end
  end

  context 'when the own local has a warning' do
    let(:own) { "#{cwd}/.claude/silos/pimp/CLAUDE.local.md" }

    before do
      session('pimp')
      write(own, "x\n" * 101)
    end

    it 'prints the warning right after the block' do
      expect(line.lines[1]).to eq(
        "local: over cap: 101/40, merge and cut #{own}\n"
      )
    end
  end

  context 'when the source is compact' do
    let(:input) do
      { 'session_id' => 'sid', 'cwd' => cwd, 'source' => 'compact' }
    end
    let(:asks) { double('asks') }

    before do
      session('silo')
      allow(Dude::Local::Asks).to receive(:new).and_return(asks)
      allow(asks).to receive(:call).and_return('restore text')
    end

    it 'prints the block, then the restore of the asks' do
      expect(line).to eq(
        "No local for silo: ask silo to add your row.\nrestore text"
      )
    end

    context 'when the own local is an idol local under the cwd' do
      before do
        session('pimp')
        write("#{cwd}/.claude/silos/pimp/CLAUDE.local.md", "pimp rules\n")
      end

      it 'prints the block, then the own local, then the restore' do
        expect(line).to eq(
          "Your local: #{cwd}/.claude/silos/pimp/CLAUDE.local.md. " \
          "#{rule}\npimp rules\n\nrestore text"
        )
      end
    end
  end

  context 'when the source is startup' do
    let(:input) do
      { 'session_id' => 'sid', 'cwd' => cwd, 'source' => 'startup' }
    end

    before do
      session('silo')
      write("#{cwd}/CLAUDE.local.md", "rules\n")
      allow(Dude::Local::Asks).to receive(:new)
    end

    it 'prints only the block without asking for the restore' do
      expect(line).to eq("Your local: #{cwd}/CLAUDE.local.md. #{rule}")
    end

    it 'does not run the restore' do
      line
      expect(Dude::Local::Asks).not_to have_received(:new)
    end
  end
end
