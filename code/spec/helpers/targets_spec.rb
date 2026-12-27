require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/target/targets'

describe Dude::Helpers::Target::Targets do
  include RR::DSL

  let(:sut) { described_class.new(words, registry, session: session) }
  let(:words) { %w[@ wren mv plum] }
  let(:session) { nil }
  let(:registry) { Object.new }
  let(:parentage) { Object.new }
  let(:selection) { Object.new }
  let(:store) { Object.new }
  let(:agents) { Object.new }
  let(:assignment) { Object.new }
  let(:parked) { Object.new }
  let(:aside) { Dude::Dudes::Aside }
  let(:move) { Dude::Helpers::Target::MoveTarget }
  let(:names) { ['wren'] }
  let(:agent_rows) { [{ 'name' => 'heron', 'sessionId' => 'h1' }] }
  let(:roster) { { 'wren' => { 'id' => 'w1', 'dom' => 'fig' } } }
  let(:parked_rows) { {} }
  let(:wanted) { [move.new('wren', 'w1', 'fig')] }

  before do
    stub(Dude::Helpers::Selection).new(words, registry) { selection }
    stub(selection).all_names { names }
    stub(registry).roster { roster }
    stub(registry).parentage { parentage }
    stub(parentage).dom { 'fig' }
    stub(Dude::Dom::Store).new(registry) { store }
    stub(store).load { [] }
    stub(Dude::Loops::Agents).new { agents }
    mock(agents).rows('--all') { agent_rows } if names.any?
    stub(Dude::Dudes::Sleep::Parked).new { parked }
    stub(parked).read { parked_rows }
  end

  describe '#call' do
    before { stub(aside).takeover(registry, words) }

    it('gives the name, id and dom of a dude with a roster row') do
      expect(sut.call).to eq(wanted)
    end

    context 'when a fork has no dom of its own' do
      let(:roster) do
        {
          'wren' => { 'id' => 'w1', 'dom' => 'fig' },
          'wren ⑂ tern' => {
            'id' => 't1', 'parent' => 'wren', 'fork' => 'tern'
          }
        }
      end

      it('gives the dom of its parent') do
        expect(sut.send(:target, 'wren ⑂ tern').dom).to eq 'fig'
      end
    end

    context 'when the dude of a roster row went on in a new session' do
      let(:agent_rows) do
        [{ 'name' => 'wren', 'id' => 'w1', 'sessionId' => 'w9', 'pid' => 1 }]
      end
      let(:wanted) { [move.new('wren', 'w9', 'fig')] }

      it('gives the live session id') { expect(sut.call).to eq(wanted) }
    end

    context 'when the roster row of a dude is off' do
      let(:agent_rows) do
        [
          {
            'name' => 'wren', 'id' => 'w1', 'sessionId' => 'w9',
            'state' => 'stopped'
          }
        ]
      end

      it('keeps the roster session id') { expect(sut.call).to eq(wanted) }
    end

    context 'when the dude is live with no roster row' do
      let(:names) { ['heron'] }
      let(:wanted) { [move.new('heron', 'h1', 'plum')] }

      before do
        stub(Dude::Dom::Assignment).new { assignment }
        stub(assignment).dom_of { 'plum' }
      end

      it('gives the id from the agents and the dom from the assignment') do
        expect(sut.call).to eq(wanted)
      end
    end

    context 'when the dude of the name went aside' do
      let(:names) { ['heron'] }
      let(:agent_rows) do
        [
          { 'name' => 'heron1', 'sessionId' => 'd1' },
          { 'name' => 'heron', 'sessionId' => 'x9' }
        ]
      end

      before do
        stub(Dude::Dom::Assignment).new { assignment }
        stub(assignment).dom_of { 'plum' }
      end

      it('gives the live id') { expect(sut.call.map(&:id)).to eq(['x9']) }
    end

    context 'when the roster row of a fork has no id' do
      let(:roster) do
        {
          'wren' => { 'id' => 'w1', 'dom' => 'fig' },
          'wren ⑂ tern' => { 'parent' => 'wren', 'fork' => 'tern' }
        }
      end
      let(:names) { ['wren ⑂ tern'] }
      let(:parked_rows) { { 'wren ⑂ tern' => { 'id' => 't1' } } }
      let(:wanted) { [move.new('wren ⑂ tern', 't1', 'fig')] }

      it('gives the id from the parked store') do
        expect(sut.call).to eq(wanted)
      end
    end

    context 'when the dude is parked with no roster row and no live session' do
      let(:names) { ['wick'] }
      let(:parked_rows) { { 'wick' => { 'id' => 'p1', 'cwd' => '/x' } } }
      let(:wanted) { [move.new('wick', 'p1', nil)] }

      it('gives the id from the parked store and no dom') do
        expect(sut.call).to eq(wanted)
      end
    end

    context 'when the caller is in the set' do
      let(:names) { %w[wren dew] }
      let(:session) { 'w1' }
      let(:roster) do
        {
          'wren' => { 'id' => 'w1', 'dom' => 'fig' },
          'dew' => { 'id' => 'd1', 'dom' => 'fig' }
        }
      end

      it('puts the caller last') do
        expect(sut.call.map(&:name)).to eq(%w[dew wren])
      end
    end

    context 'when the caller comes from the environment' do
      let(:sut) { described_class.new(words, registry) }
      let(:names) { %w[wren dew] }
      let(:roster) do
        {
          'wren' => { 'id' => 'w1', 'dom' => 'fig' },
          'dew' => { 'id' => 'd1', 'dom' => 'fig' }
        }
      end

      before { mock(ENV).[]('CLAUDE_CODE_SESSION_ID') { 'w1' } }

      it('puts the caller from ENV last') do
        expect(sut.call.map(&:name)).to eq(%w[dew wren])
      end
    end

    context 'when the set is empty' do
      let(:names) { [] }

      it('gives an empty list') { expect(sut.call).to eq([]) }
    end

    context 'when a fork of the name is live too' do
      let(:names) { ['otter'] }
      let(:roster) { {} }
      let(:agent_rows) do
        [
          { 'name' => 'otter ⑂ fig', 'sessionId' => 'f9', 'pid' => 2 },
          { 'name' => 'otter', 'sessionId' => 'o9', 'pid' => 1 }
        ]
      end

      before do
        stub(Dude::Dom::Assignment).new { assignment }
        stub(assignment).dom_of { 'plum' }
      end

      it('gives only the live session of the name') do
        expect(sut.call).to eq([move.new('otter', 'o9', 'plum')])
      end
    end

    context 'when two running sessions have the name of a roster row' do
      let(:agent_rows) do
        [
          {
            'name' => 'wren', 'id' => 'w1', 'sessionId' => 'w9',
            'state' => 'idle'
          },
          {
            'name' => 'wren', 'id' => 'w2', 'sessionId' => 'w8',
            'state' => 'idle'
          }
        ]
      end
      let(:refused) { [SystemExit, 'failed: more than one dude named wren'] }

      it('refuses the name') { expect { sut.call }.to raise_error(*refused) }
    end

    context 'when two live rows have the name of a roster row' do
      let(:roster) { { 'wren' => { 'id' => 'w9', 'dom' => 'fig' } } }
      let(:agent_rows) do
        [
          { 'name' => 'wren', 'id' => 'w2', 'sessionId' => 'w8', 'pid' => 1 },
          { 'name' => 'wren', 'id' => 'w1', 'sessionId' => 'w9', 'pid' => 2 }
        ]
      end

      it('gives the live session of the roster id') do
        expect(sut.send(:target, 'wren').id).to eq 'w9'
      end
    end

    context 'when a dead row has the name of a roster row' do
      let(:agent_rows) do
        [{ 'name' => 'wren', 'id' => 'w1', 'sessionId' => 'w9' }]
      end

      it('gives the roster id') do
        expect(sut.send(:target, 'wren').id).to eq 'w1'
      end
    end

    context 'when the dude went on after /clear' do
      let(:agent_rows) do
        [{ 'name' => 'wren', 'id' => 'w5', 'sessionId' => 'w5', 'pid' => 7 }]
      end

      it('takes the new id of the live row') do
        expect(sut.send(:target, 'wren').id).to eq 'w5'
      end
    end

    context 'when a fork with no id in its roster row is live' do
      let(:roster) { { 'wren ⑂ tern' => { 'fork' => 'tern' } } }
      let(:agent_rows) do
        [{ 'name' => 'wren ⑂ tern', 'sessionId' => 'k9', 'pid' => 3 }]
      end

      it('gives the live session id') do
        expect(sut.send(:target, 'wren ⑂ tern').id).to eq 'k9'
      end
    end

    context 'when the live session of a roster row has no session id' do
      let(:agent_rows) do
        [
          {
            'name' => 'wren', 'id' => 'w1',
            'sessionId' => nil, 'state' => 'idle'
          }
        ]
      end

      it('gives the roster id') { expect(sut.call).to eq(wanted) }
    end
  end

  describe 'takeover' do
    let(:off) { described_class.new(words, registry, takeover: false) }

    context 'when takeover is on' do
      before { mock(aside).takeover(registry, words) }

      it('sets aside the removed dudes that the words name') { sut.call }
    end

    context 'when takeover is off' do
      before { dont_allow(aside).takeover }

      it('sets nothing aside') { off.call }
    end
  end
end
