require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/block'
require 'fileutils'
require 'json'
require 'tmpdir'

describe Dude::Local::Block do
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
  let(:input) { { 'session_id' => 'sid', 'cwd' => cwd } }
  let(:rules) { 'RULES' }
  let(:eli) { double('eli', call: 'ok eli') }

  before do
    allow(Dude::Silo::Eli).to receive(:rules).and_return(rules)
    allow(Dude::Silo::Eli).to receive(:new).and_return(eli)
  end

  def write(path, text = '')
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

  def block
    described_class.new(input, claude).call
  end

  context 'when the session is a silo' do
    before { session('silo') }

    it 'names its root local and the rule' do
      write("#{cwd}/CLAUDE.local.md", 'x')

      expect(block).to eq(
        "Your local: #{cwd}/CLAUDE.local.md.\n#{rules}"
      )
    end

    it 'says the local is missing and to ask silo' do
      expect(block).to eq('No local for silo: ask silo to add your row.')
    end

    it 'lists the forks of its own index' do
      write(
        "#{cwd}/CLAUDE.local.md",
        "# Locals\n\n- silo ⑂ zim: zim/CLAUDE.local.md\n" \
        "- silo ⑂ ash: ash/CLAUDE.local.md\n"
      )

      expect(block.lines.last.chomp).to eq(
        "Your forks' locals: zim: #{cwd}/zim/CLAUDE.local.md, " \
        "ash: #{cwd}/ash/CLAUDE.local.md"
      )
    end

    it 'lists no rows of another silo' do
      write(
        "#{cwd}/CLAUDE.local.md",
        "# Locals\n\n- rec ⑂ fandango: fandango/CLAUDE.local.md\n"
      )

      expect(block.lines.count).to eq(2)
    end

    it 'lists no plain-words fork row' do
      write(
        "#{cwd}/CLAUDE.local.md",
        "# Locals\n\n- silo ⑂ zim: Zim work goes here.\n"
      )

      expect(block.lines.count).to eq(2)
    end

    it 'adds no forks line without an index' do
      write("#{cwd}/CLAUDE.local.md", 'x')

      expect(block.lines.count).to eq(2)
    end
  end

  context 'when the named session has a missing cwd' do
    let(:cwd) { "#{tmp}/gone" }

    before do
      write(
        "#{claude}/sessions/1.json",
        JSON.generate('sessionId' => 'sid', 'name' => 'silo')
      )
    end

    it 'says nothing' do
      expect(block).to be_nil
    end
  end

  context 'when the session has no name and an existing cwd' do
    before do
      FileUtils.mkdir_p(cwd)
      write("#{claude}/sessions/1.json", JSON.generate('sessionId' => 'sid'))
    end

    it 'says nothing' do
      expect(block).to eq('')
    end
  end

  context 'when the session is a fork in its home' do
    before { session('silo ⑂ zim') }

    it 'names the fork local and the parent rule' do
      write("#{cwd}/CLAUDE.local.zim.md", 'x')

      expect(block).to eq(
        "Your local: #{cwd}/CLAUDE.local.zim.md (fork of silo). " \
          "Your parent's local is not yours.\n#{rules}"
      )
    end

    it 'says the fork local is missing' do
      expect(block).to eq(
        'No local for silo ⑂ zim: ask silo to add your row.'
      )
    end
  end

  context 'when the fork belongs to a sibling silo' do
    let(:cwd) { "#{tmp}/silos/silo" }

    before do
      session('nag ⑂ fandango')
      write("#{tmp}/silos/nag/CLAUDE.local.md", 'x')
      write("#{tmp}/silos/nag/CLAUDE.local.fandango.md", 'x')
    end

    it 'names the local under the parent silo home' do
      expect(block).to eq(
        "Your local: #{tmp}/silos/nag/CLAUDE.local.fandango.md " \
        "(fork of nag). " \
          "Your parent's local is not yours.\n#{rules}"
      )
    end
  end

  context 'when the sibling dir is not a silo home' do
    let(:cwd) { "#{tmp}/silos/silo" }

    before do
      session('nag ⑂ fandango')
      FileUtils.mkdir_p("#{tmp}/silos/nag")
      write("#{cwd}/.claude/silos/nag/CLAUDE.local.md", 'x')
      write("#{cwd}/.claude/silos/nag/CLAUDE.local.fandango.md", 'x')
    end

    it 'takes the silo dir under home' do
      expect(block).to eq(
        "Your local: #{cwd}/.claude/silos/nag/CLAUDE.local.fandango.md " \
          "(fork of nag). Your parent's local is not yours.\n#{rules}"
      )
    end
  end

  context 'when the fork is indexed by the parent silo home' do
    let(:cwd) { "#{tmp}/silos/silo" }

    before do
      session('nag ⑂ fandango')
      write(
        "#{tmp}/silos/nag/CLAUDE.local.md",
        "# Locals\n\n- fandango: fandango/CLAUDE.local.md\n"
      )
      write("#{tmp}/silos/nag/fandango/CLAUDE.local.md", 'x')
    end

    it 'names the indexed local under the parent silo home' do
      expect(block).to start_with(
        "Your local: #{tmp}/silos/nag/fandango/CLAUDE.local.md (fork of nag)."
      )
    end
  end

  context 'when the fork parent has no local and is not the home' do
    before { session('elle ⑂ local') }

    it 'says no local for the fork' do
      expect(block).to eq(
        'No local for elle ⑂ local: ask silo to add your row.'
      )
    end
  end

  context 'when the session is a pimp idol with a silo dir' do
    before do
      session('pimp')
      FileUtils.mkdir_p("#{cwd}/.claude/silos/pimp")
    end

    context 'when the silo local is missing' do
      before { expect(Dude::Silo::Eli).not_to receive(:new) }

      it 'does not lint the missing local' do
        block
      end
    end

    context 'when the silo dir exists without a local' do
      before { write("#{cwd}/CLAUDE.local.md", "root\n") }

      it 'names the missing local in the silo dir' do
        expect(block).to eq(
          "Your local: #{cwd}/.claude/silos/pimp/CLAUDE.local.md " \
            "(missing, create it).\n#{rules}"
        )
      end
    end
  end

  context 'when the session is a pdd idol with the home index of rec forks' do
    let(:cwd) { "#{tmp}/rec" }

    before do
      session('pdd')
      write(
        "#{cwd}/CLAUDE.local.md",
        "# Locals\n\n- rec ⑂ fandango: fandango/CLAUDE.local.md\n"
      )
      write("#{cwd}/.claude/silos/pdd/CLAUDE.local.md", 'x')
    end

    it 'adds no forks line from the home index' do
      expect(block).to eq(
        "Your local: #{cwd}/.claude/silos/pdd/CLAUDE.local.md.\n#{rules}"
      )
    end
  end

  context 'when the session is a don with an index of its forks' do
    let(:cwd) { "#{tmp}/rec" }

    before do
      session('rec')
      write("#{cwd}/CLAUDE.md", "| @rec | don |\n")
      write(
        "#{cwd}/CLAUDE.local.md",
        "# Locals\n\n- rec ⑂ fandango: fandango/CLAUDE.local.md\n"
      )
    end

    it 'lists its forks' do
      expect(block.lines.last.chomp).to eq(
        "Your forks' locals: fandango: #{cwd}/fandango/CLAUDE.local.md"
      )
    end
  end

  context 'when the session is an idol' do
    let(:cwd) { "#{tmp}/dev" }

    before { session('pimp') }

    it 'names the idol local under the home' do
      write("#{cwd}/.claude/silos/pimp/CLAUDE.local.md", 'x')

      expect(block).to eq(
        "Your local: #{cwd}/.claude/silos/pimp/CLAUDE.local.md.\n#{rules}"
      )
    end
  end

  context 'when the own local cannot be read' do
    before do
      session('silo')
      write("#{cwd}/CLAUDE.local.md", 'x')
      File.chmod(0o000, "#{cwd}/CLAUDE.local.md")
    end

    it 'names the local and keeps the rule' do
      expect(block).to eq(
        "Your local: #{cwd}/CLAUDE.local.md.\n#{rules}"
      )
    end
  end

  context 'when the parent local index cannot be read by a fork' do
    before do
      session('silo ⑂ zim')
      write("#{cwd}/CLAUDE.local.md", "# Locals\n\n- zim: x\n")
      write("#{cwd}/CLAUDE.local.zim.md", 'x')
      File.chmod(0o000, "#{cwd}/CLAUDE.local.md")
    end

    it 'takes the fork local next to the parent' do
      expect(block).to eq(
        "Your local: #{cwd}/CLAUDE.local.zim.md (fork of silo). " \
        "#{described_class::PARENT}\n#{rules}"
      )
    end
  end

  context 'when the idol silo dir is a symlink' do
    let(:cwd) { "#{tmp}/home" }

    before do
      session('dude.kent')
      write("#{tmp}/real/kent/CLAUDE.local.md", 'x')
      FileUtils.mkdir_p("#{cwd}/.claude/silos")
      File.symlink("#{tmp}/real/kent", "#{cwd}/.claude/silos/kent")
    end

    it 'names the real path of the local' do
      expect(block).to eq(
        "Your local: #{tmp}/real/kent/CLAUDE.local.md.\n#{rules}"
      )
    end
  end

  context 'when eli finds a hit in the own local' do
    before do
      session('silo')
      write("#{cwd}/CLAUDE.local.md", 'x')
      allow(eli).to receive(:call).and_return("#{cwd}/CLAUDE.local.md:3 bad\n")
    end

    it 'prints the lines of eli after the rules' do
      expect(block).to eq(
        "Your local: #{cwd}/CLAUDE.local.md.\nRULES\n" \
        "#{cwd}/CLAUDE.local.md:3 bad"
      )
    end
  end

  context 'when eli is not installed' do
    before do
      session('silo')
      write("#{cwd}/CLAUDE.local.md", 'x')
      allow(eli).to receive(:call).and_return('bad eli: not found')
    end

    it 'prints the bad eli under the rules' do
      expect(block).to eq(
        "Your local: #{cwd}/CLAUDE.local.md.\nRULES\nbad eli: not found"
      )
    end
  end

  describe 'fix order' do
    let(:owned) { "#{cwd}/CLAUDE.local.md" }

    before do
      session('silo')
      write(owned, 'x')
      allow_any_instance_of(Dude::Local::Resolver)
        .to receive(:owned_path).and_return(owned)
      allow(eli).to receive(:hits).and_return(['hit:3 bad'])
    end

    def fixed
      described_class.new(input, claude).call(fix: true)
    end

    it 'tells the fix with the path of the local' do
      expect(fixed).to eq(
        "Your local: #{cwd}/CLAUDE.local.md.\n" \
        "Fix your local now. Keep the meaning of each ruling that still " \
        "holds; cut one that is done or replaced by a newer one. " \
        "Then run `eli #{cwd}/CLAUDE.local.md` until it passes. " \
        "Say nothing to the human about it.\nRULES"
      )
    end

    context 'when the session is a fork' do
      let(:owned) { "#{cwd}/CLAUDE.local.zim.md" }

      before { session('silo ⑂ zim') }

      it 'tells the fix with the path of the fork local' do
        expect(fixed).to eq(
          "Your local: #{cwd}/CLAUDE.local.zim.md (fork of silo). " \
          "#{described_class::PARENT}\n" \
          "Fix your local now. Keep the meaning of each ruling that still " \
          "holds; cut one that is done or replaced by a newer one. " \
          "Then run `eli #{cwd}/CLAUDE.local.zim.md` until it passes. " \
          "Say nothing to the human about it.\nRULES"
        )
      end
    end

    context 'when eli has no hits' do
      before { allow(eli).to receive(:hits).and_return([]) }

      it 'tells no fix order' do
        expect(fixed).to eq("Your local: #{cwd}/CLAUDE.local.md.\nRULES")
      end
    end
  end

  describe 'merge order' do
    let(:owned) { "#{cwd}/CLAUDE.local.md" }
    let(:merge) { double('merge', rows: rows) }
    let(:rows) { ['Jan 6 9:00 AM sale at nune'] }
    let(:sentence) { "Your local: #{cwd}/CLAUDE.local.md." }
    let(:order) do
      "#{described_class::MERGE_ORDER} " \
        "Then run `eli #{owned}` until it passes. " \
        'Say nothing to the human about it.'
    end

    before do
      session('silo')
      write(owned, 'x')
      allow_any_instance_of(Dude::Local::Resolver)
        .to receive(:owned_path).and_return(owned)
      allow(eli).to receive(:hits).and_return(['hit:3 bad'])
    end

    def fixed
      described_class.new(input, claude).call(fix: true, merge: merge)
    end

    it 'prints the merge order and the words after the fix order' do
      expect(fixed).to eq(
        "#{sentence}\n#{described_class::FIX_ORDER}\n#{order}\n" \
        "#{rows.first}\nRULES"
      )
    end

    it 'prints the finish once' do
      expect(fixed.scan('Then run').size).to eq(1)
    end

    it 'gives the rows the room left under the limit' do
      head = [sentence, described_class::FIX_ORDER, order].join("\n")
      room = Dude::Local::Restore::LIMIT - Dude::Local::Size.of(head)
      expect(merge).to receive(:rows).with(room).and_return([])
      fixed
    end

    context 'when the merge has no rows' do
      let(:rows) { [] }

      it 'tells the fix order with its finish' do
        expect(fixed).to eq(
          "#{sentence}\n#{described_class::FIX_ORDER} " \
          "Then run `eli #{owned}` until it passes. " \
          "Say nothing to the human about it.\nRULES"
        )
      end
    end

    context 'when there is no fix' do
      it 'prints the merge order after the sentence' do
        expect(described_class.new(input, claude).call(merge: merge)).to eq(
          "#{sentence}\n#{order}\n#{rows.first}\nRULES"
        )
      end
    end
  end
end
