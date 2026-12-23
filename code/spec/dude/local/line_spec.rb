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
    'Write each ruling of the human there, with the date, ' \
      'in clean words: no swearing, the meaning kept.'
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
      expect(line.lines[1]).to eq("local: over 100 lines #{own}:101\n")
    end
  end
end
