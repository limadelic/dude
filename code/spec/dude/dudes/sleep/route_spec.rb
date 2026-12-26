require 'dude/dudes/sleep/route'

RSpec.describe Dude::Dudes::Sleep::Route do
  let(:sut) { described_class.new('walter', 'roster-session', nil, parked) }
  let(:parked) { Dude::Dudes::Sleep::Parked.new('/fixture/off.json') }
  let(:rows) do
    [
      {
        'name' => 'walter', 'sessionId' => 'other-session',
        'id' => 'o1', 'state' => 'busy', 'pid' => 4242
      }
    ]
  end

  before do
    allow_any_instance_of(Dude::Loops::Agents).to receive(:rows) { rows }
  end

  it 'finds a live row by name when its session is another one' do
    expect(sut.live).to eq rows.first
  end

  it 'finds a stopped row by name' do
    stopped = {
      'name' => 'walter', 'sessionId' => 'other', 'id' => 's1',
      'state' => 'stopped'
    }
    allow_any_instance_of(Dude::Loops::Agents).to receive(:rows) { [stopped] }
    expect(sut.stopped).to eq stopped
  end

  it 'finds a parked row when no job is stopped' do
    row = { 'id' => 'p1', 'cwd' => '/fixture/walter' }
    allow_any_instance_of(Dude::Loops::Agents).to receive(:rows) { [] }
    allow(parked).to receive(:read) { { 'walter' => row } }
    expect(sut.parked).to eq row
  end

  it 'takes the cwd of the stopped row' do
    stopped = {
      'name' => 'walter', 'id' => 's1', 'cwd' => '/fixture/job',
      'state' => 'stopped'
    }
    allow_any_instance_of(Dude::Loops::Agents).to receive(:rows) { [stopped] }
    expect(sut.cwd).to eq '/fixture/job'
  end
end
