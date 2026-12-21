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

  def line
    described_class.new(input, claude).call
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
    before do
      session('silo')
      write(own, "rules\n")
    end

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
      expect(line).to eq('No local for pimp: ask silo to add your row.')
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

    before do
      session('silo')
      write(own, "- dude local: Y\n")
    end

    it 'prints only the local path line' do
      expect(line).to eq("Your local: #{own}.")
    end

    it 'leaves the local unchanged' do
      line
      expect(File.read(own)).to eq("- dude local: Y\n")
    end
  end

  context 'when the source is compact' do
    let(:input) do
      {
        'session_id' => 'sid', 'cwd' => cwd, 'source' => 'compact',
        'hook_event_name' => 'SessionStart', 'transcript_path' => 'x.jsonl'
      }
    end
    let(:merge) { double('merge', mark: nil) }
    let(:writer) { double('writer', call: 4321) }

    before do
      session('silo')
      write(own, "rules\n")
      allow(Dude::Local::Merge).to receive(:new).and_return(merge)
      allow(Dude::Local::Writer).to receive(:new).and_return(writer)
    end

    it 'prints only the local path line' do
      expect(line).to eq("Your local: #{own}.")
    end

    it 'gives the writer the input, the merge and the block' do
      line
      expect(Dude::Local::Writer).to have_received(:new)
        .with(input, merge, an_instance_of(Dude::Local::Block))
    end

    context 'when the writer spawns a minion' do
      it 'marks the merge' do
        local = described_class.new(input, claude)
        local.call
        local.mark
        expect(merge).to have_received(:mark)
      end
    end

    context 'when the writer gives no pid' do
      let(:writer) { double('writer', call: nil) }

      it 'marks nothing' do
        local = described_class.new(input, claude)
        local.call
        local.mark
        expect(merge).not_to have_received(:mark)
      end
    end

    it 'marks nothing before the call' do
      described_class.new(input, claude).mark
      expect(merge).not_to have_received(:mark)
    end
  end
end
