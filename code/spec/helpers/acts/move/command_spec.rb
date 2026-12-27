require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/helpers/acts/move_command'
require_relative '../../../examples/usage_examples'
require 'fileutils'
require 'tmpdir'

describe Dude::Helpers::Acts::MoveCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[@ wren mv plum] }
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
  let(:dudes) { [Dude::Helpers::MoveTarget.new('wren', 'w1', 'fig')] }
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

  describe 'without a filter' do
    let(:words) { %w[mv plum] }

    it 'needs a name and moves nothing' do
      expect_refusal("failed: mv needs a name\n") { sut.call }
      expect(calls).to eq([])
    end
  end

  describe '#call' do
    it 'moves the dude, sets its row, then sorts the new dom' do
      expect { sut.call }
        .to output("moved wren: dom/fig🔴 → dom/plum🎳\n").to_stdout
      expect(calls).to eq(
        [[:move, 'wren', 'plum'], [:roster, 'wren', 'plum'], [:sort, 'plum']]
      )
    end

    context 'when the set has two dudes' do
      let(:dudes) do
        [
          Dude::Helpers::MoveTarget.new('wren', 'w1', 'fig'),
          Dude::Helpers::MoveTarget.new('dew', 'd1', 'fig')
        ]
      end

      it 'moves each dude in the order of the list, then sorts the dom once' do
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

    context 'when the first CLAUDE.md cannot be written' do
      let(:wren_home) { Dir.mktmpdir }
      let(:dew_home) { Dir.mktmpdir }
      let(:wren_file) { File.join(wren_home, 'CLAUDE.md') }
      let(:dew_file) { File.join(dew_home, 'CLAUDE.md') }
      let(:dudes) do
        [
          Dude::Helpers::MoveTarget.new('wren', 'w1', 'fig'),
          Dude::Helpers::MoveTarget.new('dew', 'd1', 'fig')
        ]
      end

      before do
        homes = { 'wren' => wren_home, 'dew' => dew_home }
        stub(Dude::Dudes::Moves::MvNames).home_of { |name| homes[name] }
        File.write(wren_file, "You are wren, a solo of fig.\n")
        File.write(dew_file, "You are dew, a solo of fig.\n")
        File.chmod(0o444, wren_file)
      end

      after do
        File.chmod(0o644, wren_file)
        FileUtils.remove_entry(wren_home)
        FileUtils.remove_entry(dew_home)
      end

      it 'leaves that file, moves both dudes and sorts the dom' do
        expect { sut.call }.to output(
          "left: #{wren_file}\n" \
          "moved wren: dom/fig🔴 → dom/plum🎳\n" \
          "moved dew: dom/fig🔴 → dom/plum🎳\n"
        ).to_stdout
        expect(File.read(wren_file)).to eq("You are wren, a solo of fig.\n")
        expect(File.read(dew_file)).to eq("You are dew, a solo of plum.\n")
        expect(calls).to eq(
          [
            [:move, 'wren', 'plum'], [:roster, 'wren', 'plum'],
            [:move, 'dew', 'plum'], [:roster, 'dew', 'plum'],
            [:sort, 'plum']
          ]
        )
      end
    end

    context 'when the dude is in the dom already' do
      let(:dudes) { [Dude::Helpers::MoveTarget.new('wren', 'w1', 'plum')] }

      it 'says so and changes nothing' do
        expect { sut.call }.to output("wren is in plum already\n").to_stdout
        expect(calls).to eq([])
      end
    end

    context 'when the set is empty' do
      let(:dudes) { [] }

      it 'moves nothing and sorts nothing' do
        expect { sut.call }.not_to output.to_stdout
        expect(calls).to eq([])
      end
    end

    context 'when the dom is a fork of a dom' do
      let(:words) { %w[@ wren mv fig ⑂ feat] }

      it 'moves the dude to the fork' do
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
      let(:words) { %w[@ wren mv dom fig] }
      let(:dudes) { [Dude::Helpers::MoveTarget.new('wren', 'w1', 'plum')] }

      it 'moves the dude to the dom' do
        expect { sut.call }
          .to output("moved wren: dom/plum🎳 → dom/fig🔴\n").to_stdout
        expect(calls).to eq(
          [[:move, 'wren', 'fig'], [:roster, 'wren', 'fig'], [:sort, 'fig']]
        )
      end
    end

    context 'when the fork is given after the word dom' do
      let(:words) { %w[@ wren mv dom fig fork feat] }
      let(:dudes) { [Dude::Helpers::MoveTarget.new('wren', 'w1', 'plum')] }

      it 'moves the dude to the fork' do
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

    context 'when the dude is live with no row' do
      let(:dudes) { [Dude::Helpers::MoveTarget.new('heron', 'h1', 'fig')] }

      it 'moves it and writes no row' do
        expect { sut.call }
          .to output("moved heron: dom/fig🔴 → dom/plum🎳\n").to_stdout
        expect(calls).to eq([[:move, 'heron', 'plum'], [:sort, 'plum']])
      end
    end

    context 'when the live dude is in the dom already' do
      let(:dudes) { [Dude::Helpers::MoveTarget.new('heron', 'h1', 'plum')] }

      it 'says so and changes nothing' do
        expect { sut.call }.to output("heron is in plum already\n").to_stdout
        expect(calls).to eq([])
      end
    end

    context 'when the live dude has no dom' do
      let(:dudes) { [Dude::Helpers::MoveTarget.new('heron', 'h1', nil)] }

      it 'shows no old label' do
        expect { sut.call }
          .to output("moved heron: no dom → dom/plum🎳\n").to_stdout
      end
    end

    context 'when the word is not a dom' do
      let(:words) { %w[@ wren mv ferret] }
      let(:renamer) { Object.new }

      before do
        stub(Dude::Dudes::Moves::Rename).new(dudes, 'ferret', registry) { renamer }
        stub(renamer).check
        stub(renamer).shared_home? { false }
        stub(renamer).write { calls << :rename }
      end

      it 'renames the set and moves nothing' do
        sut.call
        expect(calls).to eq([:rename])
      end
    end

    context 'when the unknown dom is given after the word dom' do
      let(:words) { %w[@ wren mv dom gecko] }

      before { stub(store).open!('gecko') { abort 'unknown dom: gecko' } }

      it 'aborts before anything moves' do
        expect { expect { sut.call }.to raise_error(SystemExit) }
          .to output("unknown dom: gecko\n").to_stderr
        expect(calls).to eq([])
      end

      it 'renames nothing' do
        dont_allow(Dude::Dudes::Moves::Rename).new
        expect { expect { sut.call }.to raise_error(SystemExit) }
          .to output.to_stderr
      end
    end

    context 'when the word dom has no dom after it' do
      let(:words) { %w[@ wren mv dom] }

      before { stub(store).open!('') { abort 'unknown dom: ' } }

      it 'renames nothing' do
        dont_allow(Dude::Dudes::Moves::Rename).new
        expect { expect { sut.call }.to raise_error(SystemExit) }
          .to output.to_stderr
      end
    end
  end
end

describe Dude::Helpers::Acts::MoveCommand, 'when the set is everybody' do
  it 'refuses it before it moves anything' do
    expect { described_class.new(%w[ls mv plum], Object.new).call }
      .to raise_error(SystemExit)
  end
end
