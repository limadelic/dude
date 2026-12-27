require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/recap/line'
require 'fileutils'
require 'json'
require 'tmpdir'

describe Dude::Local::Recap::Line do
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
      allow(Dude::Local::Recap::Writer).to receive(:new)
    end

    let(:tidy) do
      "Your local: #{own}. Tidy the whole local: one short line per key, " \
        'cut what is done or old, move the details of a dude to its local, ' \
        '40 lines and 6 KB at most. Never cut or reword the riley line.'
    end

    it('orders the tidy after the path') { expect(line).to eq(tidy) }

    it 'spawns nothing' do
      line
      expect(Dude::Local::Recap::Writer).not_to have_received(:new)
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
      allow(Dude::Local::Recap::Merge).to receive(:new).and_return(merge)
      allow(merge).to receive(:locked) { |&block| block.call }
      allow(Dude::Local::Recap::Writer).to receive(:new).and_return(writer)
    end

    it 'runs the writer with the merge and the block' do
      line
      expect(Dude::Local::Recap::Writer).to have_received(:new)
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

  describe 'two recap runs of one session' do
    let(:held) { Queue.new }
    let(:release) { Queue.new }
    let(:transcript) { "#{tmp}/session.jsonl" }
    let(:word) do
      {
        'type' => 'user', 'timestamp' => '2030-01-06T09:00:00.000Z',
        'origin' => { 'kind' => 'human' }, 'promptSource' => 'typed',
        'uuid' => 'typed-uuid',
        'message' => { 'role' => 'user', 'content' => 'ship it' }
      }
    end
    let(:input) do
      {
        'session_id' => 'sid', 'cwd' => cwd,
        'hook_event_name' => 'PreCompact', 'transcript_path' => transcript
      }
    end
    let(:summary) do
      "The local at #{own} holds all state. Keep only this path."
    end

    before do
      local_of('silo')
      File.write(transcript, "#{JSON.generate(word)}\n")
    end

    it 'writes the new words one time' do
      allow_any_instance_of(Dude::Local::Recap::Marker).to receive(:time)
        .and_wrap_original do |original|
          time = original.call
          if Thread.current[:hold]
            held.push(:held)
            release.pop
          end
          time
        end
      first = Thread.new do
        Thread.current[:hold] = true
        line
      end
      held.pop
      second = Thread.new { line }
      expect(second.join(0.5)).to be_nil
      release.push(:go)
      first.join
      second.join
      expect(File.read(own).scan('- ship it').size).to eq(1)
    end

    context 'when two sessions write one local at once' do
      let(:other_transcript) { "#{tmp}/other.jsonl" }
      let(:other_input) do
        input.merge(
          'session_id' => 'sid2', 'transcript_path' => other_transcript
        )
      end
      let(:other_word) do
        word.merge(
          'uuid' => 'other-uuid',
          'message' => { 'role' => 'user', 'content' => 'other words' }
        )
      end

      before do
        File.write(
          "#{claude}/sessions/2.json",
          JSON.generate('sessionId' => 'sid2', 'name' => 'silo')
        )
        File.write(other_transcript, "#{JSON.generate(other_word)}\n")
      end

      def other_line
        block = Dude::Local::Block.new(other_input, claude)
        Dude::Local::Recap::Line.new(other_input, block).call
      end

      it 'keeps the words of both, one time each' do
        allow_any_instance_of(Dude::Local::Recap::Marker).to receive(:time)
          .and_wrap_original do |original|
            if Thread.current[:hold]
              held.push(:held)
              release.pop
            end
            original.call
          end
        first = Thread.new do
          Thread.current[:hold] = true
          line
        end
        held.pop
        second = Thread.new { other_line }
        blocked = second.join(0.5).nil?
        release.push(:go)
        first.join
        second.join
        text = File.read(own)
        expect(blocked).to be(true)
        expect(text.scan('- ship it').size).to eq(1)
        expect(text.scan('- other words').size).to eq(1)
      end
    end

    context 'when the lock file cannot be opened' do
      before { File.write("#{claude}/dude", 'not a folder') }

      it 'saves the words and prints the summary' do
        expect(line).to eq(summary)
        expect(File.read(own)).to include('- ship it')
      end
    end

    context 'when another recap keeps the lock past the limit' do
      before { stub_const('Dude::Local::Recap::Lock::LIMIT', 0.2) }

      it 'saves the words and prints the summary' do
        holder = Thread.new do
          Dude::Local::Recap::Merge.new(transcript).locked(own) do
            held.push(:held)
            release.pop
          end
        end
        expect(held.pop(timeout: 5)).to eq(:held)
        expect(line).to eq(summary)
        expect(File.read(own)).to include('- ship it')
        release.push(:go)
        holder.join
      end
    end
  end
end
