require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/moves/mv_names'
require_relative '../../../../lib/dude/dudes/sleep/parked'
require_relative '../../../../lib/dude/dudes/aside'
require_relative '../../../../lib/dude/helpers/target/move_target'
require 'fileutils'
require 'json'
require 'tmpdir'

describe Dude::Dudes::Moves::MvNames do
  let(:root) { File.realpath(Dir.mktmpdir) }
  let(:roster) { File.join(root, 'roster.json') }
  let(:home) { File.join(root, 'fig/.claude/silos/otter') }

  before do
    allow(Dude::Transcript::DudeRegistry).to receive(:path).and_return(roster)
    allow(Dude::Loops::Agents).to receive(:new).and_return(double(rows: []))
    allow(Dude::Dudes::Moves::SessionRename).to receive(:new)
      .and_return(double(call: nil))
    allow(Dude::Dudes::Sleep::Parked).to receive(:new)
      .and_return(Dude::Dudes::Sleep::Parked.new(File.join(root, 'off.json')))
  end

  after { FileUtils.remove_entry(root) }

  def fresh = Dude::Transcript::DudeRegistry.new.tap(&:load)

  def rename(name, dom, id = 'o1')
    move = Dude::Helpers::Target::MoveTarget.new(name, id, dom)
    described_class.rename([move], 'wren', fresh)
  end

  def write_roster(silos)
    data = { 'silos' => silos, 'doms' => { 'fig' => {}, 'plum' => {} } }
    File.write(roster, JSON.generate(data))
  end

  def write_home(dir, claude, local)
    FileUtils.mkdir_p(dir)
    File.write(File.join(dir, 'CLAUDE.md'), claude)
    File.write(File.join(dir, 'CLAUDE.local.md'), local)
  end

  def read_home(dir, file)
    File.read(File.join(dir, file), encoding: 'UTF-8')
  end

  context 'when the home is the dude and his own fork alone' do
    before do
      write_roster(
        'otter' => { 'id' => 'o1', 'dom' => 'fig', 'home' => home },
        'otter ⑂ fig' => {
          'id' => 'f1', 'dom' => 'fig', 'parent' => 'otter', 'home' => home
        }
      )
      write_home(home, "You are otter.\n", "# otter\n")
    end

    it 'gives the first line of both files the new name' do
      rename('otter', 'fig')
      new_home = fresh.roster.dig('wren', 'home')
      expect(read_home(new_home, 'CLAUDE.md')).to eq("You are wren.\n")
      expect(read_home(new_home, 'CLAUDE.local.md')).to eq("# wren\n")
    end
  end

  context 'when another dude has the same home' do
    before do
      write_roster(
        'otter' => { 'id' => 'o1', 'dom' => 'fig', 'home' => home },
        'finch' => { 'id' => 'f2', 'dom' => 'fig', 'home' => home }
      )
      write_home(home, "You are otter.\n", "# otter\n")
    end

    it 'keeps both files byte for byte' do
      rename('otter', 'fig')
      expect(read_home(home, 'CLAUDE.md')).to eq("You are otter.\n")
      expect(read_home(home, 'CLAUDE.local.md')).to eq("# otter\n")
    end
  end

  context 'when a removed dude has the same home' do
    before do
      write_roster(
        'otter' => { 'id' => 'o1', 'dom' => 'fig', 'home' => home },
        'finch' => {
          'id' => 'f2', 'dom' => 'fig', 'home' => home, 'removed' => true
        }
      )
      write_home(home, "You are otter.\n", "# otter\n")
    end

    it 'keeps both files byte for byte and names the row wren' do
      rename('otter', 'fig')
      expect(fresh.roster.dig('wren', 'home')).to eq(home)
      expect(read_home(home, 'CLAUDE.md')).to eq("You are otter.\n")
      expect(read_home(home, 'CLAUDE.local.md')).to eq("# otter\n")
    end
  end

  context 'when a removed dude steps aside for a new one' do
    let(:walter) { File.join(root, 'fig/.claude/silos/walter') }

    before do
      write_roster(
        'walter' => {
          'id' => 'w1', 'dom' => 'fig', 'home' => walter, 'removed' => true
        }
      )
      write_home(walter, "You are walter.\n", "# walter\n")
    end

    it 'gives the first line of both files the new name in its home' do
      Dude::Dudes::Aside.new('walter', fresh).call('walter1')
      new_home = File.join(root, 'fig/.claude/silos/walter1')
      expect(File.file?(File.join(new_home, 'CLAUDE.md'))).to be true
      expect(read_home(new_home, 'CLAUDE.md')).to eq("You are walter1.\n")
      expect(read_home(new_home, 'CLAUDE.local.md')).to eq("# walter1\n")
    end
  end

  context 'when a dude is renamed twice in the dom plum' do
    let(:plum) { File.join(root, 'plum/.claude/silos/otter') }

    before do
      write_roster('otter' => { 'id' => 'o1', 'dom' => 'plum', 'home' => plum })
      write_home(
        plum,
        "You are otter, a solo of plum.\nkeep me\n",
        "# otter\n\n## Locals\n\n- otter: x\n"
      )
    end

    it 'changes the name twice and keeps the rest of the files' do
      rename('otter', 'plum')
      wren = fresh.roster.dig('wren', 'home')
      expect(read_home(wren, 'CLAUDE.md'))
        .to eq("You are wren, a solo of plum.\nkeep me\n")
      expect(read_home(wren, 'CLAUDE.local.md'))
        .to eq("# wren\n\n## Locals\n\n- otter: x\n")

      described_class.rename(
        [Dude::Helpers::Target::MoveTarget.new('wren', 'o1', 'plum')], 'walt', fresh
      )
      walt = fresh.roster.dig('walt', 'home')
      expect(read_home(walt, 'CLAUDE.md'))
        .to eq("You are walt, a solo of plum.\nkeep me\n")
      expect(read_home(walt, 'CLAUDE.local.md'))
        .to eq("# walt\n\n## Locals\n\n- otter: x\n")
    end
  end
end
