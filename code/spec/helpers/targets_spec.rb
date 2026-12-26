require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/targets'

describe Dude::Helpers::Targets do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[@ wren mv plum] }
  let(:registry) { Object.new }
  let(:selection) { Object.new }
  let(:store) { Object.new }
  let(:agents) { Object.new }
  let(:assignment) { Object.new }
  let(:names) { ['wren'] }
  let(:caller_id) { nil }
  let(:agent_rows) { [{ 'name' => 'heron', 'sessionId' => 'h1' }] }
  let(:calls) { [] }
  let(:roster) { { 'wren' => { 'id' => 'w1', 'dom' => 'fig' } } }

  before do
    stub(ENV).[]('CLAUDE_CODE_SESSION_ID') { caller_id }
    stub(Dude::Helpers::Selection).new(words, registry) { selection }
    stub(selection).all_names { names }
    stub(registry).roster { roster }
    stub(registry).parentage { Dude::Dudes::Parentage.new(roster) }
    stub(Dude::Dom::Store).new(registry) { store }
    stub(store).load { [] }
    stub(Dude::Loops::Agents).new { agents }
    stub(agents).rows('--all') { calls << [:rows] && agent_rows }
    stub(Dude::Dom::Assignment).new do |loaded|
      calls << [:assignment, loaded]
      assignment
    end
    stub(assignment).dom_of { |row| calls << [:dom_of, row['name']] && 'plum' }
  end

  describe '#call' do
    before { stub(Dude::Dudes::Aside).takeover(registry, words) }

    it 'gives a fork with no dom the dom of its parent' do
      stub(ENV).[] { nil }
      roster['wren'] = { 'id' => 'w1', 'dom' => 'fig' }
      roster['wren ⑂ tern'] = {
        'id' => 't1', 'parent' => 'wren', 'fork' => 'tern'
      }

      expect(sut.send(:target, 'wren ⑂ tern').dom).to eq 'fig'
    end

    it 'gives the name, id and dom of a dude with a roster row' do
      expect(sut.call).to eq(
        [Dude::Helpers::MoveTarget.new('wren', 'w1', 'fig')]
      )
      expect(calls).to eq([[:rows]])
    end

    it 'sets aside the removed dudes that the words name before it picks' do
      mock(Dude::Dudes::Aside).takeover(registry, words)
      sut.call
    end

    it 'sets nothing aside when takeover is off' do
      dont_allow(Dude::Dudes::Aside).takeover
      described_class.new(words, registry, takeover: false).call
    end

    context 'when the dude of a roster row went on in a new session' do
      let(:agent_rows) do
        [{ 'name' => 'wren', 'id' => 'w1', 'sessionId' => 'w9' }]
      end

      it 'gives the live session id' do
        expect(sut.call).to eq(
          [Dude::Helpers::MoveTarget.new('wren', 'w9', 'fig')]
        )
      end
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

      it 'keeps the roster session id' do
        expect(sut.call).to eq(
          [Dude::Helpers::MoveTarget.new('wren', 'w1', 'fig')]
        )
      end
    end

    context 'when the dude is live with no roster row' do
      let(:names) { ['heron'] }

      it 'gives the id from the agents and the dom from the assignment' do
        expect(sut.call).to eq(
          [Dude::Helpers::MoveTarget.new('heron', 'h1', 'plum')]
        )
        expect(calls).to eq([[:rows], [:assignment, []], [:dom_of, 'heron']])
      end
    end

    context 'when the dude is parked with no roster row and no live session' do
      let(:names) { ['wick'] }
      let(:parked) { Object.new }

      before do
        stub(Dude::Dudes::Parked).new { parked }
        stub(parked).read { { 'wick' => { 'id' => 'p1', 'cwd' => '/x' } } }
      end

      it 'gives the id from the parked store and no dom' do
        expect(sut.call).to eq(
          [Dude::Helpers::MoveTarget.new('wick', 'p1', nil)]
        )
      end
    end

    context 'when the caller is in the set' do
      let(:names) { %w[wren dew] }
      let(:caller_id) { 'w1' }
      let(:roster) do
        {
          'wren' => { 'id' => 'w1', 'dom' => 'fig' },
          'dew' => { 'id' => 'd1', 'dom' => 'fig' }
        }
      end

      it 'puts the caller last' do
        expect(sut.call.map(&:name)).to eq(%w[dew wren])
      end
    end

    context 'when the set is empty' do
      let(:names) { [] }

      it 'gives an empty list' do
        expect(sut.call).to eq([])
      end
    end
    context 'when two running sessions have the name of a roster row' do
      let(:agent_rows) do
        [
          {
            'name' => 'wren', 'id' => 'w1',
            'sessionId' => 'w9', 'state' => 'idle'
          },
          {
            'name' => 'wren', 'id' => 'w2',
            'sessionId' => 'w8', 'state' => 'idle'
          }
        ]
      end

      it 'refuses the name' do
        expect { sut.call }.to raise_error(
          SystemExit, 'failed: more than one dude named wren'
        )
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

      it 'gives the roster id' do
        expect(sut.call).to eq(
          [Dude::Helpers::MoveTarget.new('wren', 'w1', 'fig')]
        )
      end
    end
  end
end
