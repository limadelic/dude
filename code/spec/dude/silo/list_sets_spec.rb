require_relative '../../spec_helper'
require_relative '../../../lib/dude/silo/list'

describe Dude::Silo::List do
  include RR::DSL

  let(:sut) { described_class.new(agents, store, registry, jobs) }
  let(:agents) { Object.new }
  let(:store) { Object.new }
  let(:registry) { Object.new }
  let(:jobs) { Object.new }
  let(:roster) { { 'alpha.one' => { 'dom' => 'alpha', 'type' => 'core' } } }
  let(:live) do
    [
      { 'name' => 'alpha.one', 'sessionId' => 'a1', 'status' => 'stale' },
      { 'name' => 'gamma', 'sessionId' => 'g1', 'status' => 'stale' }
    ]
  end

  before do
    stub(registry).roster { roster }
    stub(registry).doms { {} }
    stub(store).load { [] }
    stub(jobs).call { [] }
    stub(agents).rows('--all') { live }
  end

  describe '#call' do
    context 'when the sets keep a live silo that is not in the roster' do
      it 'keeps that silo' do
        expect(sut.call(sets: [['gamma']])).to include('gamma')
      end

      it 'leaves out a roster silo outside the sets' do
        expect(sut.call(sets: [['gamma']])).not_to include('alpha.one')
      end
    end
  end
end
