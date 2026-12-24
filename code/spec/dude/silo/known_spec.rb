require 'spec_helper'
require 'dude/silo/known'

RSpec.describe Dude::Silo::Known do
  it 'leaves out a session with no name' do
    rows = [{ 'name' => 'dude' }, { 'sessionId' => 'x' }]
    agents = instance_double(Dude::Loops::Agents, rows:)
    allow(Dude::Loops::Agents).to receive(:new).and_return(agents)
    parked = instance_double(Dude::Silo::Parked, read: {})
    allow(Dude::Silo::Parked).to receive(:new).and_return(parked)
    registry = double(removed: [], known: [])

    expect(described_class.new(registry).names).to eq(%w[dude])
  end
end
