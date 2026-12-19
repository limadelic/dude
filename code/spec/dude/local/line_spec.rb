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
  let(:rules) { 'RULES' }
  let(:eli) { double('eli', call: 'ok eli', hits: []) }

  before do
    allow(Dude::Silo::Eli).to receive(:rules).and_return(rules)
    allow(Dude::Silo::Eli).to receive(:new).and_return(eli)
  end

  def write(path, text)
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, text)
  end

  def fix_order(path)
    "Fix your local now. Keep the meaning of each ruling that still " \
      "holds; cut one that is done or replaced by a newer one. " \
      "Then run `eli #{path}` until it passes. " \
      'Say nothing to the human about it.'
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

    it 'prints no keys line' do
      expect(line).to eq("Your local: #{cwd}/CLAUDE.local.md.\n#{rules}")
    end

    context 'when the source is startup' do
      let(:input) do
        { 'session_id' => 'sid', 'cwd' => cwd, 'source' => 'startup' }
      end

      it 'prints no keys line' do
        expect(line).to eq("Your local: #{cwd}/CLAUDE.local.md.\n#{rules}")
      end
    end

    context 'when the source is resume' do
      let(:input) do
        { 'session_id' => 'sid', 'cwd' => cwd, 'source' => 'resume' }
      end

      it 'prints no keys line' do
        expect(line).to eq("Your local: #{cwd}/CLAUDE.local.md.\n#{rules}")
      end
    end

    context 'when the source is clear' do
      let(:input) do
        { 'session_id' => 'sid', 'cwd' => cwd, 'source' => 'clear' }
      end

      it 'prints no keys line' do
        expect(line).to eq("Your local: #{cwd}/CLAUDE.local.md.\n#{rules}")
      end
    end

    context 'when the source is compact' do
      let(:input) do
        {
          'session_id' => 'sid', 'cwd' => cwd, 'source' => 'compact',
          'hook_event_name' => 'SessionStart'
        }
      end

      before do
        allow(Dude::Local::Asks).to receive(:new)
          .and_return(double('asks', call: 'restore text'))
      end

      it 'prints no keys line before the restore' do
        expect(line).to eq(
          "Your local: #{cwd}/CLAUDE.local.md.\n#{rules}\nrestore text"
        )
      end
    end
  end

  context 'when the own local is the cwd root local' do
    before do
      session('silo')
      write("#{cwd}/CLAUDE.local.md", "rules\n")
    end

    it 'prints only the block' do
      expect(line).to eq(
        "Your local: #{cwd}/CLAUDE.local.md.\n#{rules}"
      )
    end
  end

  context 'when the own local is an idol local under the cwd' do
    before do
      session('pimp')
      write("#{cwd}/.claude/silos/pimp/CLAUDE.local.md", "pimp rules\n")
    end

    it 'prints the block, then the content of the own local' do
      expect(line).to eq(
        "Your local: #{cwd}/.claude/silos/pimp/CLAUDE.local.md.\n" \
        "#{rules}\npimp rules\n"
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

  context 'when the event is a prompt' do
    let(:input) do
      {
        'session_id' => 'sid', 'cwd' => cwd,
        'hook_event_name' => 'UserPromptSubmit'
      }
    end

    before do
      session('silo')
      write("#{cwd}/CLAUDE.local.md", "- dude local: Y\n")
      allow(Dude::Local::Asks).to receive(:new)
    end

    it 'prints only the local path' do
      expect(line).to eq("Your local: #{cwd}/CLAUDE.local.md")
    end

    it 'leaves the local unchanged' do
      line
      expect(File.read("#{cwd}/CLAUDE.local.md")).to eq("- dude local: Y\n")
    end

    it 'does not run the restore' do
      line
      expect(Dude::Local::Asks).not_to have_received(:new)
    end
  end

  context 'when the source is compact' do
    let(:input) do
      {
        'session_id' => 'sid', 'cwd' => cwd, 'source' => 'compact',
        'hook_event_name' => 'SessionStart'
      }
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
          "Your local: #{cwd}/.claude/silos/pimp/CLAUDE.local.md.\n" \
          "#{rules}\npimp rules\n\nrestore text"
        )
      end
    end

    context 'when the own local fails eli' do
      before do
        session('silo')
        write("#{cwd}/CLAUDE.local.md", "rules\n")
        allow_any_instance_of(Dude::Local::Resolver)
          .to receive(:owned_path).and_return("#{cwd}/CLAUDE.local.md")
        allow(eli).to receive(:call).and_return('hit:3 bad')
        allow(eli).to receive(:hits).and_return(['hit:3 bad'])
      end

      it 'prints the fix order right after the local, then the eli lines' do
        expect(line).to eq(
          "Your local: #{cwd}/CLAUDE.local.md.\n" \
          "#{fix_order("#{cwd}/CLAUDE.local.md")}\n" \
          "hit:3 bad\n#{rules}\nrestore text"
        )
      end
    end

    context 'when the don own local fails eli' do
      let(:cwd) { "#{tmp}/rec" }
      let(:dom) { "#{tmp}/dom" }
      let(:registry) do
        double('registry', load: nil, roster: roster, doms: doms)
      end
      let(:roster) do
        { 'rec' => { 'type' => 'core', 'dom' => 'rec', 'home' => cwd } }
      end
      let(:doms) { { 'rec' => { 'path' => dom, 'don' => 'rec' } } }

      before do
        session('rec')
        write("#{dom}/CLAUDE.local.md", "rules\n")
        allow(Dude::Transcript::SiloRegistry).to receive(:new)
          .and_return(registry)
        allow(eli).to receive(:call).and_return('hit:3 bad')
        allow(eli).to receive(:hits).and_return(['hit:3 bad'])
      end

      it 'prints the fix order right after the dom local, then the eli lines' do
        expect(line).to eq(
          "Your local: #{dom}/CLAUDE.local.md.\n" \
          "#{fix_order("#{dom}/CLAUDE.local.md")}\n" \
          "hit:3 bad\n#{rules}\nrestore text"
        )
      end
    end

    context 'when the own local passes eli' do
      before do
        session('silo')
        write("#{cwd}/CLAUDE.local.md", "rules\n")
        allow_any_instance_of(Dude::Local::Resolver)
          .to receive(:owned_path).and_return("#{cwd}/CLAUDE.local.md")
      end

      it 'prints the block and the restore without a fix order' do
        expect(line).to eq(
          "Your local: #{cwd}/CLAUDE.local.md.\n#{rules}\nrestore text"
        )
      end
    end

    context 'when eli fails to run on the own local' do
      before do
        session('silo')
        write("#{cwd}/CLAUDE.local.md", "rules\n")
        allow_any_instance_of(Dude::Local::Resolver)
          .to receive(:owned_path).and_return("#{cwd}/CLAUDE.local.md")
        allow(eli).to receive(:call).and_return('bad eli: not found')
      end

      it 'prints the bad eli under the rules without a fix order' do
        expect(line).to eq(
          "Your local: #{cwd}/CLAUDE.local.md.\n#{rules}\n" \
          "bad eli: not found\nrestore text"
        )
      end
    end

    context 'when the local is a fork of a parent local that fails eli' do
      let(:cwd) { "#{tmp}/silo" }

      before do
        session('silo ⑂ zim')
        write("#{cwd}/CLAUDE.local.zim.md", 'x')
        allow_any_instance_of(Dude::Local::Resolver)
          .to receive(:owned_path).and_return(nil)
        allow(eli).to receive(:call).and_return('hit:3 bad')
        allow(eli).to receive(:hits).and_return(['hit:3 bad'])
      end

      it 'prints the eli lines without a fix order' do
        expect(line).to eq(
          "Your local: #{cwd}/CLAUDE.local.zim.md (fork of silo). " \
          "#{Dude::Local::Block::PARENT}\n#{rules}\nhit:3 bad\n" \
          "local: no path row for zim #{cwd}/CLAUDE.local.md:1\n" \
          "x\nrestore text"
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
      expect(line).to eq(
        "Your local: #{cwd}/CLAUDE.local.md.\n#{rules}"
      )
    end

    it 'does not run the restore' do
      line
      expect(Dude::Local::Asks).not_to have_received(:new)
    end
  end

  context 'when the own local fails eli on startup or resume' do
    let(:asks) { double('asks', call: 'restore text') }

    before do
      session('silo')
      write("#{cwd}/CLAUDE.local.md", "rules\n")
      allow(Dude::Local::Asks).to receive(:new).and_return(asks)
      allow_any_instance_of(Dude::Local::Resolver)
        .to receive(:owned_path).and_return("#{cwd}/CLAUDE.local.md")
      allow(eli).to receive(:call).and_return('hit:3 bad')
      allow(eli).to receive(:hits).and_return(['hit:3 bad'])
    end

    context 'when the source is startup' do
      let(:input) do
        { 'session_id' => 'sid', 'cwd' => cwd, 'source' => 'startup' }
      end

      it 'prints no fix order' do
        expect(line).not_to include('Fix your local now')
      end
    end

    context 'when the source is resume' do
      let(:input) do
        { 'session_id' => 'sid', 'cwd' => cwd, 'source' => 'resume' }
      end

      it 'prints the block and the eli lines without the restore' do
        expect(line).to eq(
          "Your local: #{cwd}/CLAUDE.local.md.\n#{rules}\nhit:3 bad"
        )
      end
    end
  end

  context 'when the source is compact and the words are new' do
    let(:input) do
      {
        'session_id' => 'sid', 'cwd' => cwd, 'source' => 'compact',
        'hook_event_name' => 'SessionStart', 'transcript_path' => 'x.jsonl'
      }
    end
    let(:merge) { double('merge', mark: nil) }

    before do
      session('silo')
      allow(Dude::Local::Merge).to receive(:new).and_return(merge)
      allow(Dude::Local::Asks).to receive(:new)
        .and_return(double('asks', call: nil))
    end

    it 'marks the merge' do
      local = described_class.new(input, claude)
      local.call
      local.mark
      expect(merge).to have_received(:mark)
    end

    it 'marks nothing before the call' do
      described_class.new(input, claude).mark
      expect(merge).not_to have_received(:mark)
    end
  end
end
