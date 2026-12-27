require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/helpers/acts/move_command'

describe Dude::Helpers::Acts::MoveCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[@ reed mv plum] }
  let(:registry) { Object.new }
  let(:targets) { Object.new }
  let(:store) { Object.new }
  let(:writer) { Object.new }
  let(:fake_move) do
    Struct.new(:dom, :name, :calls) do
      def check = nil
      def call = calls << [:move, name, dom]
    end
  end
  let(:sort) { Object.new }
  let(:dudes) { [Dude::Helpers::MoveTarget.new('reed', 'r1', 'fig')] }
  let(:calls) { [] }
  let(:roster) do
    {
      'reed' => { 'id' => 'r1', 'dom' => 'fig' },
      'crow' => { 'id' => 'c1', 'dom' => 'fig', 'parent' => 'reed' },
      'wren' => { 'id' => 'w1', 'dom' => 'elk', 'parent' => 'reed' }
    }
  end
  let(:doms) do
    {
      'fig' => { 'label' => '~/dom/fig🔴' },
      'elk' => { 'label' => '~/dom/elk🦁' },
      'plum' => { 'label' => '~/dom/plum🎳' }
    }
  end

  before do
    stub(Dude::Helpers::Targets).new(words, registry, takeover: false) { targets }
    stub(Dude::Dudes::Aside).takeover
    stub(Dude::Dudes::Aside).plan { [] }
    stub(targets).call { dudes }
    stub(registry).roster { roster }
    stub(registry).doms { doms }
    stub(Dude::Dom::Store).new(registry) { store }
    stub(store).open!
    stub(store).known? { |name| doms.key?(name) }
    stub(Dude::Dudes::Roster).new { writer }
    stub(writer).move { |_, name, dom| calls << [:roster, name, dom] }
    stub(Dude::Dom::Jobs::Move).new { |dom, name| fake_move.new(dom, name, calls) }
    stub(Dude::Dom::Jobs::Sort).new { |dom| calls << [:sort, dom] && sort }
    stub(sort).call
  end

  describe 'a parent with a fork in its dom' do
    let(:fork_line) { "moved crow: dom/fig🔴 → dom/plum🎳\n" }

    it 'moves the fork with the parent and prints a line for each' do
      expect { sut.call }
        .to output("moved reed: dom/fig🔴 → dom/plum🎳\n#{fork_line}").to_stdout
      expect(calls).to include([:move, 'reed', 'plum'], [:move, 'crow', 'plum'])
    end

    it 'moves a removed fork with its parent too' do
      roster['crow']['removed'] = true
      expect { sut.call }.to output(/moved crow/).to_stdout
      expect(calls).to include([:move, 'crow', 'plum'])
    end

    it 'moves a fork with no dom with its parent' do
      roster['tern'] = { 'id' => 't1', 'parent' => 'reed', 'fork' => 'tern' }
      expect { sut.call }.to output(/moved tern/).to_stdout
      expect(calls).to include([:move, 'tern', 'plum'])
    end

    it 'leaves a fork that is in another dom' do
      expect { sut.call }.to output(/moved reed/).to_stdout
      expect(calls).not_to include([:move, 'wren', 'plum'])
    end
  end

  describe 'a fork typed by name as well as its parent' do
    let(:dudes) do
      [
        Dude::Helpers::MoveTarget.new('reed', 'r1', 'fig'),
        Dude::Helpers::MoveTarget.new('crow', 'c1', 'fig')
      ]
    end

    it 'moves the fork once' do
      expect { sut.call }
        .to output(
          "moved reed: dom/fig🔴 → dom/plum🎳\n" \
          "moved crow: dom/fig🔴 → dom/plum🎳\n"
        ).to_stdout
      expect(calls.count { |call| call == [:move, 'crow', 'plum'] }).to eq(1)
    end
  end

  describe 'a fork that is its own parent' do
    let(:roster) do
      {
        'reed' => { 'id' => 'r1', 'dom' => 'fig', 'parent' => 'reed' }
      }
    end

    it 'moves it once and does not loop' do
      expect { sut.call }.to output(/moved reed/).to_stdout
      expect(calls.count { |call| call[0] == :move }).to eq(1)
    end
  end

  describe 'a fork that cannot move' do
    before do
      stub(Dude::Dom::Jobs::Move).new do |dom, name|
        raise 'dom error: no job named crow' if name == 'crow'

        fake_move.new(dom, name, calls)
      end
    end

    it 'writes nothing and raises for the fork' do
      expect { sut.call }
        .to raise_error('dom error: no job named crow')
        .and output('').to_stdout
      expect(calls).to eq([])
    end
  end

  describe 'mv NEW dom X' do
    let(:words) { %w[@ reed mv pine dom plum] }
    let(:unfork) { Object.new }
    let(:renamer) { Object.new }
    let(:home_move) { Object.new }
    let(:fresh_roster) do
      {
        'pine' => { 'id' => 'r1', 'dom' => 'fig' },
        'crow' => { 'id' => 'c1', 'dom' => 'fig', 'parent' => 'pine' }
      }
    end
    let(:fresh) do
      Struct.new(:roster, :doms) { def load = nil }.new(fresh_roster, doms)
    end

    before do
      stub(Dude::Dudes::Moves::Unfork).new { unfork }
      stub(unfork).call
      stub(Dude::Dudes::Moves::Rename).new { renamer }
      stub(renamer).check
      stub(renamer).shared_home? { false }
      stub(renamer).write
      stub(Dude::Transcript::DudeRegistry).new { fresh }
      stub(Dude::Dudes::Moves::Relocate::Move).new { home_move }
      stub(home_move).call
    end

    it 'moves the fork with the name the parent has after the rename' do
      expect { sut.call }.to output(/moved pine/).to_stdout
      expect(calls).to include([:move, 'crow', 'plum'])
    end

    context 'when a fork is off' do
      before do
        stub(Dude::Dom::Jobs::Move).new do |dom, name|
          raise 'dom error: no job named crow' if name == 'crow'

          fake_move.new(dom, name, calls)
        end
      end

      it 'writes nothing: no rename, no home, no move' do
        dont_allow(renamer).write
        dont_allow(unfork).call
        dont_allow(home_move).call
        expect { sut.call }
          .to raise_error('dom error: no job named crow')
          .and output('').to_stdout
        expect(calls).to eq([])
      end
    end

    context 'when the new name is taken' do
      before do
        stub(renamer).check { abort 'failed: pine is there already' }
      end

      it 'writes nothing: no rename, no home, no move' do
        dont_allow(renamer).write
        dont_allow(unfork).call
        dont_allow(home_move).call
        expect { expect { sut.call }.to raise_error(SystemExit) }
          .to output("failed: pine is there already\n").to_stderr
        expect(calls).to eq([])
      end
    end
  end

  describe 'a plain rename with an off fork' do
    let(:words) { %w[@ reed mv pine] }
    let(:renamer) { Object.new }

    before do
      stub(Dude::Dudes::Moves::Rename).new { renamer }
      stub(renamer).check
      stub(renamer).shared_home? { false }
      stub(renamer).write { calls << :rename }
      stub(Dude::Dom::Jobs::Move).new { raise 'dom error: no job named crow' }
    end

    it 'renames and moves nothing' do
      sut.call
      expect(calls).to eq([:rename])
    end
  end
end
