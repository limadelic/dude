require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/move_command'
require_relative 'usage_examples'

describe Dude::Helpers::MoveCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[silo wren mv plum] }
  let(:registry) { Object.new }
  let(:targets) { Object.new }
  let(:store) { Object.new }
  let(:writer) { Object.new }
  let(:mover) { Object.new }
  let(:sort) { Object.new }
  let(:silos) { [Dude::Helpers::MoveTarget.new('wren', 'w1', 'fig')] }
  let(:calls) { [] }
  let(:roster) do
    {
      'wren' => { 'id' => 'w1', 'dom' => 'fig' },
      'dew' => { 'id' => 'd1', 'dom' => 'fig' }
    }
  end
  let(:doms) do
    {
      'fig' => { 'label' => '~/dom/fig🔴' },
      'fig ⑂ feat' => { 'label' => '~/dom/fig🔴⑂feat' },
      'plum' => { 'label' => '~/dom/plum🎳' }
    }
  end

  before do
    stub(Dude::Helpers::Targets).new(words, registry) { targets }
    stub(targets).call { silos }
    stub(registry).roster { roster }
    stub(registry).doms { doms }
    stub(Dude::Dom::Store).new(registry) { store }
    stub(store).open!
    stub(store).known? { |name| doms.key?(name) }
    stub(Dude::Silo::Roster).new { writer }
    stub(writer).move { |_, name, dom| calls << [:roster, name, dom] }
    stub(Dude::Dom::Move).new { |dom, name| calls << [:move, name, dom] && mover }
    stub(mover).call
    stub(Dude::Dom::Sort).new { |dom| calls << [:sort, dom] && sort }
    stub(sort).call
  end

  describe 'without a filter' do
    let(:words) { %w[mv plum] }

    it 'needs a name and moves nothing' do
      expect do
        expect { sut.call }.to raise_error(SystemExit)
      end.to output("failed: mv needs a name\n").to_stderr
      expect(calls).to eq([])
    end
  end

  describe '#call' do
    it 'moves the silo, sets its row, then sorts the new dom' do
      expect { sut.call }
        .to output("moved wren: dom/fig🔴 → dom/plum🎳\n").to_stdout
      expect(calls).to eq(
        [[:move, 'wren', 'plum'], [:roster, 'wren', 'plum'], [:sort, 'plum']]
      )
    end

    context 'when the set has two silos' do
      let(:silos) do
        [
          Dude::Helpers::MoveTarget.new('wren', 'w1', 'fig'),
          Dude::Helpers::MoveTarget.new('dew', 'd1', 'fig')
        ]
      end

      it 'moves each silo in the order of the list, then sorts the dom once' do
        expect { sut.call }.to output(/moved wren.*moved dew/m).to_stdout
        expect(calls).to eq(
          [
            [:move, 'wren', 'plum'], [:roster, 'wren', 'plum'],
            [:move, 'dew', 'plum'], [:roster, 'dew', 'plum'],
            [:sort, 'plum']
          ]
        )
      end
    end

    context 'when the silo is in the dom already' do
      let(:silos) { [Dude::Helpers::MoveTarget.new('wren', 'w1', 'plum')] }

      it 'says so and changes nothing' do
        expect { sut.call }.to output("wren is in plum already\n").to_stdout
        expect(calls).to eq([])
      end
    end

    context 'when the set is empty' do
      let(:silos) { [] }

      it 'moves nothing and sorts nothing' do
        expect { sut.call }.not_to output.to_stdout
        expect(calls).to eq([])
      end
    end

    context 'when the dom is a fork of a dom' do
      let(:words) { %w[silo wren mv fig ⑂ feat] }

      it 'moves the silo to the fork' do
        expect { sut.call }
          .to output("moved wren: dom/fig🔴 → dom/fig🔴⑂feat\n").to_stdout
        expect(calls).to eq(
          [
            [:move, 'wren', 'fig ⑂ feat'],
            [:roster, 'wren', 'fig ⑂ feat'],
            [:sort, 'fig ⑂ feat']
          ]
        )
      end
    end

    context 'when the dom is given after the word dom' do
      let(:words) { %w[silo wren mv dom fig] }
      let(:silos) { [Dude::Helpers::MoveTarget.new('wren', 'w1', 'plum')] }

      it 'moves the silo to the dom' do
        expect { sut.call }
          .to output("moved wren: dom/plum🎳 → dom/fig🔴\n").to_stdout
        expect(calls).to eq(
          [[:move, 'wren', 'fig'], [:roster, 'wren', 'fig'], [:sort, 'fig']]
        )
      end
    end

    context 'when the fork is given after the word dom' do
      let(:words) { %w[silo wren mv dom fig fork feat] }
      let(:silos) { [Dude::Helpers::MoveTarget.new('wren', 'w1', 'plum')] }

      it 'moves the silo to the fork' do
        expect { sut.call }
          .to output("moved wren: dom/plum🎳 → dom/fig🔴⑂feat\n").to_stdout
        expect(calls).to eq(
          [
            [:move, 'wren', 'fig ⑂ feat'],
            [:roster, 'wren', 'fig ⑂ feat'],
            [:sort, 'fig ⑂ feat']
          ]
        )
      end
    end

    context 'when the silo is live with no row' do
      let(:silos) { [Dude::Helpers::MoveTarget.new('heron', 'h1', 'fig')] }

      it 'moves it and writes no row' do
        expect { sut.call }
          .to output("moved heron: dom/fig🔴 → dom/plum🎳\n").to_stdout
        expect(calls).to eq([[:move, 'heron', 'plum'], [:sort, 'plum']])
      end
    end

    context 'when the live silo is in the dom already' do
      let(:silos) { [Dude::Helpers::MoveTarget.new('heron', 'h1', 'plum')] }

      it 'says so and changes nothing' do
        expect { sut.call }.to output("heron is in plum already\n").to_stdout
        expect(calls).to eq([])
      end
    end

    context 'when the live silo has no dom' do
      let(:silos) { [Dude::Helpers::MoveTarget.new('heron', 'h1', nil)] }

      it 'shows no old label' do
        expect { sut.call }
          .to output("moved heron: no dom → dom/plum🎳\n").to_stdout
      end
    end

    context 'when the word is not a dom' do
      let(:words) { %w[silo wren mv ferret] }
      let(:renamer) { Object.new }

      before do
        stub(Dude::Silo::Rename).new(silos, 'ferret', registry) { renamer }
        stub(renamer).call { calls << :rename }
      end

      it 'renames the set and moves nothing' do
        sut.call
        expect(calls).to eq([:rename])
      end
    end

    context 'when the unknown dom is given after the word dom' do
      let(:words) { %w[silo wren mv dom gecko] }

      before { stub(store).open!('gecko') { abort 'unknown dom: gecko' } }

      it 'aborts before anything moves' do
        expect { expect { sut.call }.to raise_error(SystemExit) }
          .to output("unknown dom: gecko\n").to_stderr
        expect(calls).to eq([])
      end

      it 'renames nothing' do
        dont_allow(Dude::Silo::Rename).new
        expect { expect { sut.call }.to raise_error(SystemExit) }
          .to output.to_stderr
      end
    end

    context 'when the word dom has no dom after it' do
      let(:words) { %w[silo wren mv dom] }

      before { stub(store).open!('') { abort 'unknown dom: ' } }

      it 'renames nothing' do
        dont_allow(Dude::Silo::Rename).new
        expect { expect { sut.call }.to raise_error(SystemExit) }
          .to output.to_stderr
      end
    end
  end
end

describe Dude::Helpers::MoveCommand, 'when the set is everybody' do
  it 'refuses it before it moves anything' do
    expect { described_class.new(%w[ls mv plum], Object.new).call }
      .to raise_error(SystemExit)
  end
end
