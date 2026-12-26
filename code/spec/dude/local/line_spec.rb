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
  before do
    allow(Dude::StatusLine::StatusFile).to receive(:load).and_return({})
    allow(Dude::StatusLine::StatusFile).to receive(:save)
  end
  let(:input) { { 'session_id' => 'sid', 'cwd' => cwd } }
  let(:own) { "#{cwd}/CLAUDE.local.md" }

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

  def local_of(name, text = "rules\n")
    session(name)
    write(own, text)
  end

  def line
    block = Dude::Local::Block.new(input, claude)
    described_class.new(input, block).call
  end

  context 'when the own local has rulings' do
    before do
      session('silo')
      write(own, "Riley: x\n- dude local: Y\n- rulings: X\n")
    end

    it 'prints only the local path line' do
      expect(line).to eq("Your local: #{own}.")
    end

    %w[startup resume clear].each do |source|
      context "when the source is #{source}" do
        let(:input) do
          { 'session_id' => 'sid', 'cwd' => cwd, 'source' => source }
        end

        it 'prints only the local path line' do
          expect(line).to eq("Your local: #{own}.")
        end
      end
    end
  end

  context 'when the own local is the cwd root local' do
    before { local_of('silo') }

    it 'prints only the local path line' do
      expect(line).to eq("Your local: #{own}.")
    end
  end

  context 'when the own local is an idol local under the cwd' do
    before do
      session('pimp')
      write("#{cwd}/.claude/silos/pimp/CLAUDE.local.md", "pimp rules\n")
    end

    it 'prints only the local path line' do
      expect(line).to eq(
        "Your local: #{cwd}/.claude/silos/pimp/CLAUDE.local.md."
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
      expect(line).to be_nil
    end
  end

  context 'when the session has no name and no local' do
    before { FileUtils.mkdir_p(cwd) }

    it 'prints nothing' do
      expect(line).to be_nil
    end
  end

  context 'when the own local is missing' do
    before { session('pimp') }

    it 'prints only the missing line' do
      expect(line).to eq('No local for pimp: ask dude to add your row.')
    end
  end

  context 'when the local is a fork of a parent local' do
    let(:cwd) { "#{tmp}/silo" }
    let(:own) { "#{cwd}/CLAUDE.local.zim.md" }

    before do
      session('silo ⑂ zim')
      write(own, 'x')
    end

    it 'prints the path line with the fork sentence' do
      expect(line).to eq(
        "Your local: #{own} (fork of silo). #{Dude::Local::Block::PARENT}"
      )
    end
  end

  context 'when the event is a prompt' do
    let(:input) do
      {
        'session_id' => 'sid', 'cwd' => cwd,
        'hook_event_name' => 'UserPromptSubmit'
      }
    end

    before { local_of('silo', "- dude local: Y\n") }

    it 'prints only the local path line' do
      expect(line).to eq("Your local: #{own}.")
    end

    it 'leaves the local unchanged' do
      line
      expect(File.read(own)).to eq("- dude local: Y\n")
    end
  end

  context 'when the status file holds bases' do
    let(:status) do
      { 'base' => { 'sid' => 10, 'other' => 20 }, 'color' => 'green' }
    end

    before do
      local_of('silo')
      allow(Dude::StatusLine::StatusFile).to receive(:load).and_return(status)
    end

    context 'when the source is startup' do
      let(:input) do
        { 'session_id' => 'sid', 'cwd' => cwd, 'source' => 'startup' }
      end

      it 'removes only the base of the session' do
        expect(Dude::StatusLine::StatusFile).to receive(:save)
          .with(claude, { 'base' => { 'other' => 20 }, 'color' => 'green' })
        line
      end
    end

    context 'when the source is clear' do
      let(:input) do
        { 'session_id' => 'sid', 'cwd' => cwd, 'source' => 'clear' }
      end

      it 'removes only the base of the session' do
        expect(Dude::StatusLine::StatusFile).to receive(:save)
          .with(claude, { 'base' => { 'other' => 20 }, 'color' => 'green' })
        line
      end
    end

    context 'when the source is resume' do
      let(:input) do
        { 'session_id' => 'sid', 'cwd' => cwd, 'source' => 'resume' }
      end

      it 'writes no status' do
        expect(Dude::StatusLine::StatusFile).not_to receive(:save)
        line
      end
    end

    context 'when the session has no base' do
      let(:input) do
        { 'session_id' => 'new', 'cwd' => cwd, 'source' => 'clear' }
      end

      it 'writes no status' do
        expect(Dude::StatusLine::StatusFile).not_to receive(:save)
        line
      end
    end

    context 'when the base is the old number form' do
      let(:status) { { 'base' => 10 } }
      let(:input) do
        { 'session_id' => 'sid', 'cwd' => cwd, 'source' => 'clear' }
      end

      it 'writes no status' do
        expect(Dude::StatusLine::StatusFile).not_to receive(:save)
        line
      end
    end
  end

  context 'when the status file is missing' do
    before { local_of('silo') }

    let(:input) { { 'session_id' => 'sid', 'cwd' => cwd, 'source' => 'clear' } }

    it 'writes no status' do
      expect(Dude::StatusLine::StatusFile).not_to receive(:save)
      line
    end
  end

  context 'when the source is compact' do
    let(:input) do
      {
        'session_id' => 'sid', 'cwd' => cwd, 'source' => 'compact',
        'hook_event_name' => 'SessionStart', 'transcript_path' => 'x.jsonl'
      }
    end

    before do
      local_of('silo')
      allow(Dude::Local::Writer).to receive(:new)
    end

    it 'prints only the local path line' do
      expect(line).to eq("Your local: #{own}.")
    end

    it 'spawns nothing' do
      line
      expect(Dude::Local::Writer).not_to have_received(:new)
    end
  end

  context 'when the event is PreCompact' do
    let(:input) do
      {
        'session_id' => 'sid', 'cwd' => cwd,
        'hook_event_name' => 'PreCompact', 'transcript_path' => 'x.jsonl'
      }
    end
    let(:merge) { double('merge', mark: nil) }
    let(:writer) { double('writer', call: true) }
    let(:summary) do
      "The local at #{own} holds all state. " \
        "Keep only this path."
    end

    before do
      local_of('silo')
      allow(Dude::Local::Merge).to receive(:new).and_return(merge)
      allow(merge).to receive(:locked) { |&block| block.call }
      allow(Dude::Local::Writer).to receive(:new).and_return(writer)
    end

    it 'runs the writer with the merge and the block' do
      line
      expect(Dude::Local::Writer).to have_received(:new)
        .with(merge, an_instance_of(Dude::Local::Block))
    end

    it 'marks the merge when the writer gives true' do
      line
      expect(merge).to have_received(:mark)
    end

    context 'when the writer gives false' do
      let(:writer) { double('writer', call: false) }

      it 'marks nothing' do
        line
        expect(merge).not_to have_received(:mark)
      end

      it 'still prints the summary' do
        expect(line).to eq(summary)
      end
    end

    it 'prints the summary with the local path' do
      expect(line).to eq(summary)
    end

    context 'when the local has a riley line' do
      before do
        write(own, "## Riley\n- riley: blorp\n## Todo\n- todo: x\n")
      end

      it 'prints the summary with the riley line and the path' do
        expect(line).to eq(
          "The local at #{own} holds all state. " \
          "Keep only the riley below and this path.\n- riley: blorp"
        )
      end
    end
  end

  context 'when the event is PreCompact and the cwd is missing' do
    let(:cwd) { "#{tmp}/gone" }
    let(:input) do
      { 'session_id' => 'sid', 'cwd' => cwd, 'hook_event_name' => 'PreCompact' }
    end

    before do
      write(
        "#{claude}/sessions/1.json",
        JSON.generate('sessionId' => 'sid', 'name' => 'silo')
      )
    end

    it 'prints nothing' do
      expect(line).to be_nil
    end
  end
end
