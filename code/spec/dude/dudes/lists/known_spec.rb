require 'spec_helper'
require 'dude/dudes/lists/known'

RSpec.describe Dude::Dudes::Lists::Known do
  let(:parked) { instance_double(Dude::Dudes::Sleep::Parked, read: {}) }

  before do
    allow(Dude::Dudes::Sleep::Parked).to receive(:new).and_return(parked)
  end

  it 'leaves out a session with no name' do
    rows = [{ 'name' => 'dude' }, { 'sessionId' => 'x' }]
    agents = instance_double(Dude::Loops::Agents, rows:)
    allow(Dude::Loops::Agents).to receive(:new).and_return(agents)
    registry = double(removed: [], known: [])

    expect(described_class.new(registry).names).to eq(%w[dude])
  end

  context 'with a removed name' do
    let(:registry) do
      double(
        removed: ['dude'], known: ['dude'],
        removed_rows: { 'dude' => { 'id' => 'own' } }
      )
    end
    let(:agents) { instance_double(Dude::Loops::Agents, rows:) }

    before do
      allow(Dude::Loops::Agents).to receive(:new).and_return(agents)
    end

    context 'when another live session has the name' do
      let(:rows) {
        [{ 'name' => 'dude', 'sessionId' => 'other', 'state' => 'idle' }]
      }

      it 'keeps the name in the names and the pool' do
        known = described_class.new(registry)
        expect(known.names).to eq(%w[dude])
        expect(known.pool).to eq(%w[dude])
      end
    end

    context 'when only his own job has the name, working' do
      let(:rows) {
        [{ 'name' => 'dude', 'sessionId' => 'own', 'state' => 'busy' }]
      }

      it 'leaves the name out of the pool' do
        expect(described_class.new(registry).pool).to eq([])
      end
    end

    context 'when only his own job has the name, stopped' do
      let(:rows) {
        [{ 'name' => 'dude', 'sessionId' => 'own', 'state' => 'stopped' }]
      }

      it 'leaves the name out of the pool' do
        expect(described_class.new(registry).pool).to eq([])
      end
    end

    context 'when another session has the name but is stopped' do
      let(:rows) {
        [{ 'name' => 'dude', 'sessionId' => 'other', 'state' => 'stopped' }]
      }

      it 'leaves the name out of the pool' do
        expect(described_class.new(registry).pool).to eq([])
      end
    end

    context 'when no live session has the name' do
      let(:rows) { [] }

      it 'leaves the name out of the pool' do
        expect(described_class.new(registry).pool).to eq([])
      end
    end
  end
end
