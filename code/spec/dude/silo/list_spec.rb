require_relative '../../spec_helper'
require_relative '../../../lib/dude/silo/list'

describe Dude::Silo::List do
  include RR::DSL

  let(:sut) { described_class.new(agents, store, dom_list) }
  let(:agents) { Object.new }
  let(:store) { Object.new }
  let(:dom_list) { Object.new }
  let(:assignment) { Object.new }
  let(:doms) { [{ 'name' => 'beta' }, { 'name' => 'alpha' }] }
  let(:dom_lines) { "beta  -  1  ~/dom/beta\nalpha  1  2  ~/dom/alpha" }
  let(:dom_of) do
    {
      'beta.one' => 'beta',
      'alpha.one' => 'alpha',
      'alpha.one ⑂ fork' => 'alpha',
      'alpha ⑂ x' => 'alpha',
      'gamma' => nil
    }
  end
  let(:live) do
    [
      { 'name' => 'alpha.one', 'state' => 'idle', 'status' => 'stale' },
      {
        'name' => 'alpha.one ⑂ fork', 'state' => 'busy', 'status' => 'stale'
      },
      { 'name' => 'beta.one', 'state' => 'waiting', 'status' => 'stale' },
      { 'name' => 'gamma', 'state' => 'idle', 'status' => 'stale' }
    ]
  end

  before do
    stub(store).load { doms }
    stub(dom_list).call(live) { dom_lines }
    mock(agents).rows('--all') { live }
    stub(Dude::Dom::Assignment).new { assignment }
    stub(assignment).dom_of { |row| dom_of[row['name']] }
  end

  describe '#call' do
    it 'prints each dom with its rows, forks under their parent, no dom last' do
      expected = [
        'beta  -  1  ~/dom/beta',
        '  beta.one  waiting',
        'alpha  1  2  ~/dom/alpha',
        '  alpha.one  idle',
        '    alpha.one ⑂ fork  busy',
        '- no dom',
        '  gamma  idle'
      ]
      expect(sut.call.split("\n")).to eq(expected)
    end

    context 'when a fork has no live parent' do
      let(:live) do
        [{ 'name' => 'alpha ⑂ x', 'state' => 'busy', 'status' => 'stale' }]
      end

      it 'prints the fork at row level under its dom' do
        expect(sut.call.split("\n")).to include('  alpha ⑂ x  busy')
      end
    end

    context 'when every row has a dom' do
      let(:live) do
        [{ 'name' => 'beta.one', 'state' => 'waiting', 'status' => 'stale' }]
      end

      it 'omits the no dom heading' do
        expect(sut.call).not_to include('- no dom')
      end
    end

    context 'when a row has only a status' do
      let(:live) { [{ 'name' => 'beta.one', 'status' => 'waiting' }] }

      it 'prints the status word' do
        expect(sut.call.split("\n")).to include('  beta.one  waiting')
      end
    end
  end

  describe '#solos' do
    let(:solo_lines) { "beta  1  1  ~/dom/beta\nalpha  0  0  ~/dom/alpha" }

    before { stub(dom_list).call { solo_lines } }

    it 'leaves out a silo that has a live fork' do
      expect(sut.solos.split("\n")).not_to include('  alpha.one  idle')
    end

    it 'skips a dom with no solos' do
      expect(sut.solos.split("\n")).not_to include('alpha  0  0  ~/dom/alpha')
    end

    it 'counts only the solos on each dom line' do
      mock(dom_list).call(live.last(2)) { solo_lines }

      expect(sut.solos.split("\n")).to include('beta  1  1  ~/dom/beta')
    end

    context 'when a fork has no live parent' do
      let(:live) do
        [
          { 'name' => 'alpha ⑂ x', 'state' => 'busy', 'status' => 'stale' },
          { 'name' => 'beta.one', 'state' => 'waiting', 'status' => 'stale' }
        ]
      end

      it 'leaves out the orphan fork' do
        expect(sut.solos.split("\n")).not_to include('  alpha ⑂ x  busy')
      end
    end

    context 'when a fork name only starts with a silo name' do
      let(:live) do
        [
          { 'name' => 'al ⑂ x', 'state' => 'busy', 'status' => 'stale' },
          { 'name' => 'alpha', 'state' => 'idle', 'status' => 'stale' }
        ]
      end

      it 'keeps the silo that has no fork' do
        expect(sut.solos.split("\n")).to include('  alpha  idle')
      end
    end
  end
end
