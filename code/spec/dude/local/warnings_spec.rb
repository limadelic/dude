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

  def snapshot
    Dir.glob("#{tmp}/**/*", File::FNM_DOTMATCH).sort.map { |file|
      File.file?(file) ? [file, File.read(file)] : file
    }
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

  context 'when a config file is a dangling symlink' do
    before { File.symlink("#{tmp}/nowhere", "#{cwd}/CLAUDE.md") }

    it 'is silent' do
      expect(warnings).to eq([])
    end
  end

  context 'when another local holds a rulings header' do
    before { write("#{cwd}/.claude/silos/nag/CLAUDE.local.md", "## Rulings\n") }

    it 'is silent' do
      expect(warnings).to eq([])
    end
  end

  context 'when another local holds a quote of the human' do
    before do
      write(
        "#{cwd}/.claude/silos/nag/CLAUDE.local.md",
        "a\nthe human, Dec 17: \"no\"\n"
      )
    end

    it 'is silent' do
      expect(warnings).to eq([])
    end
  end

  context 'when the own CLAUDE.md quotes a phrase without the human' do
    before do
      write("#{cwd}/CLAUDE.md", "the call is \"most likely\"\n")
    end

    it 'is silent' do
      expect(warnings).to eq([])
    end
  end

  context 'when the own CLAUDE.md quotes the human' do
    before { write("#{cwd}/CLAUDE.md", "Dec 17, the human says \"no\"\n") }

    it 'names the config line' do
      expect(warnings).to eq(
        ["local: human quote in own config #{cwd}/CLAUDE.md:1"]
      )
    end
  end

  context 'when an own agent quotes the human' do
    before do
      write("#{cwd}/.claude/agents/kent.md", "Dec 17, the human says \"no\"\n")
    end

    it 'names the config line' do
      expect(warnings).to eq(
        ["local: human quote in own config #{cwd}/.claude/agents/kent.md:1"]
      )
    end
  end

  context 'when an own skill quotes the human' do
    before do
      write(
        "#{cwd}/.claude/skills/x/SKILL.md",
        "a\nDec 17, the human says \"no\"\n"
      )
    end

    it 'names the config line' do
      expect(warnings).to eq(
        ["local: human quote in own config #{cwd}/.claude/skills/x/SKILL.md:2"]
      )
    end
  end

  context 'when the own local is over 40 lines' do
    let(:cap) { "local: over cap: 41/40, merge and cut #{own}" }

    before { write(own, "x\n" * 41) }

    it 'prints the count and the cap' do
      expect(warnings).to eq([cap])
    end

    it 'counts every line, ruling or not' do
      write(own, "the human, Dec 17: \"no\"\n" * 41)
      expect(warnings).to eq([cap])
    end

    it 'is silent at 40 lines' do
      write(own, "x\n" * 40)
      expect(warnings).to eq([])
    end

    context 'when the session is the compact source' do
      let(:input) do
        { 'session_id' => 'sid', 'cwd' => cwd, 'source' => 'compact' }
      end

      it 'adds the merge line' do
        expect(warnings).to eq(
          [
            cap,
            'Merge rulings that say the same thing. ' \
            'Cut each ruling a later one replaces.'
          ]
        )
      end
    end
  end

  context 'when an own line is over 500 chars' do
    before { write(own, "a\n#{'x' * 501}\n") }

    it 'names the long line' do
      expect(warnings).to eq(["local: line over 500 chars #{own}:2"])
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

    it 'names the row line as not a path' do
      expect(warnings).to eq(["local: index row is not a path #{own}:3"])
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

  context 'when the own local cannot be read' do
    before do
      write(own, "the human says \"x\"\n" * 101)
      File.chmod(0o000, own)
    end

    it 'is silent and does not raise' do
      expect(warnings).to eq([])
    end
  end

  context 'when the own CLAUDE.md is a dir' do
    before { FileUtils.mkdir_p("#{cwd}/CLAUDE.md") }

    it 'is silent and does not raise' do
      expect(warnings).to eq([])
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

  context 'when the warnings are read' do
    before do
      write("#{cwd}/CLAUDE.md", "the human says \"no\"\n")
      write("#{cwd}/.claude/silos/nag/CLAUDE.local.md", "## Rulings\n")
    end

    it 'writes no file' do
      before_state = snapshot
      warnings
      expect(snapshot).to eq(before_state)
    end
  end
end
