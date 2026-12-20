require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/move_command'

describe Dude::Helpers::MoveCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[silo wren move plum] }
  let(:registry) { Object.new }
  let(:selection) { Object.new }
  let(:store) { Object.new }
  let(:writer) { Object.new }
  let(:mover) { Object.new }
  let(:sort) { Object.new }
  let(:agents) { Object.new }
  let(:assignment) { Object.new }
  let(:names) { ['wren'] }
  let(:live_dom) { 'fig' }
  let(:agent_rows) { [{ 'name' => 'heron', 'sessionId' => 'h1' }] }
  let(:caller_id) { nil }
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
    stub(ENV).[]('CLAUDE_CODE_SESSION_ID') { caller_id }
    stub(Dude::Helpers::Selection).new(words, registry) { selection }
    stub(selection).all_names { names }
    stub(registry).roster { roster }
    stub(registry).doms { doms }
    stub(Dude::Dom::Store).new(registry) { store }
    stub(store).verify!
    stub(store).load { [] }
    stub(Dude::Loops::Agents).new { agents }
    stub(agents).rows('--all') { agent_rows }
    stub(Dude::Dom::Assignment).new { assignment }
    stub(assignment).dom_of { live_dom }
    stub(Dude::Silo::Roster).new { writer }
    stub(writer).move { |_, name, dom| calls << [:roster, name, dom] }
    stub(Dude::Dom::Move).new { |dom, name| calls << [:move, name, dom] && mover }
    stub(mover).call
    stub(Dude::Dom::Sort).new { |dom| calls << [:sort, dom] && sort }
    stub(sort).call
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
      let(:names) { %w[wren dew] }

      it 'moves each silo, then sorts the dom once' do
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

    context 'when the caller is in the set' do
      let(:names) { %w[wren dew] }
      let(:caller_id) { 'w1' }

      it 'moves the caller last' do
        expect { sut.call }.to output(/moved dew.*moved wren/m).to_stdout
      end
    end

    context 'when the silo is in the dom already' do
      let(:roster) { { 'wren' => { 'id' => 'w1', 'dom' => 'plum' } } }

      it 'says so and changes nothing' do
        expect { sut.call }.to output("wren is in plum already\n").to_stdout
        expect(calls).to eq([])
      end
    end

    context 'when the set is empty' do
      let(:names) { [] }

      it 'moves nothing and sorts nothing' do
        expect { sut.call }.not_to output.to_stdout
        expect(calls).to eq([])
      end
    end

    context 'when the dom is a fork of a dom' do
      let(:words) { %w[silo wren move fig ⑂ feat] }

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

    context 'when the silo is live with no row' do
      let(:names) { ['heron'] }

      it 'moves it and writes no row' do
        expect { sut.call }
          .to output("moved heron: dom/fig🔴 → dom/plum🎳\n").to_stdout
        expect(calls).to eq([[:move, 'heron', 'plum'], [:sort, 'plum']])
      end
    end

    context 'when the live silo is in the dom already' do
      let(:names) { ['heron'] }
      let(:live_dom) { 'plum' }

      it 'says so and changes nothing' do
        expect { sut.call }.to output("heron is in plum already\n").to_stdout
        expect(calls).to eq([])
      end
    end

    context 'when the live silo has no dom' do
      let(:names) { ['heron'] }
      let(:live_dom) { nil }

      it 'shows no old label' do
        expect { sut.call }
          .to output("moved heron: no dom → dom/plum🎳\n").to_stdout
      end
    end

    context 'when the caller is live with no row' do
      let(:names) { %w[heron wren] }
      let(:caller_id) { 'h1' }

      it 'moves the caller last' do
        expect { sut.call }.to output(/moved wren.*moved heron/m).to_stdout
        expect(calls.last(2)).to eq([[:move, 'heron', 'plum'], [:sort, 'plum']])
      end
    end

    context 'when the dom is unknown' do
      let(:words) { %w[silo wren move gecko] }

      before { stub(store).verify! { abort 'unknown dom: gecko' } }

      it 'aborts before anything moves' do
        expect { expect { sut.call }.to raise_error(SystemExit) }
          .to output("unknown dom: gecko\n").to_stderr
        expect(calls).to eq([])
      end
    end
  end
end
