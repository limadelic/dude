require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/power/relaunch'

describe Dude::Helpers::Power::Relaunch do
  include RR::DSL

  let(:sut) { described_class.new(targets) }
  let(:session) { '1f23195b-1111-4222-8333-444455556666' }
  let(:folder) { '/fixture/dom/fig' }
  let(:job) { '1a2b3c4d' }
  let(:parked) { Object.new }
  let(:status) { Object.new }
  let(:live) { [] }

  before do
    stub(Dude::Dudes::Sleep::Parked).new { parked }
    stub(Dir).home { '/fixture' }
    stub(status).success? { true }
    stub(Dude::Launch::Child).capture2('claude', 'agents', '--json') do
      [JSON.generate(live.map { |row| row.merge('pid' => 4242) }), status]
    end
  end

  context 'when the second on finds a live session with no state' do
    let(:targets) { [['robin', session, folder]] }
    let(:live) { [{ 'name' => 'robin', 'id' => job }] }

    before do
      stub(parked).read do
        { 'robin' => { 'id' => '5e6f7a8b', 'color' => 'green' } }
      end
    end

    it 'fails with the no state line only and keeps the parked row' do
      dont_allow(parked).forget
      expect(sut.call).to eq([['robin', :failed, "no state for job #{job}"]])
    end
  end

  context 'when Revive fails one dude and brings up the other' do
    let(:targets) do
      [['robin', session, folder], ['wren', '9c8d7e6f-x', folder]]
    end
    let(:robin_wake) { Object.new }
    let(:wren_wake) { Object.new }
    let(:revive) { Object.new }

    before do
      stub(robin_wake).call { 'job1' }
      stub(wren_wake).call { 'job2' }
      stub(Dude::Dudes::Sleep::Wake).new('robin', session, folder) { robin_wake }
      stub(Dude::Dudes::Sleep::Wake).new('wren', '9c8d7e6f-x', folder) { wren_wake }
      stub(Dude::Dudes::Sleep::Revive).new(
        {
          'robin' => 'job1',
          'wren' => 'job2'
        }
      ) do
        revive
      end
      stub(revive).call { {} }
      stub(revive).failed { { 'robin' => "no state for job #{job}" } }
    end

    it 'settles the failed dude with its line and the other as launched' do
      expect(sut.call).to eq(
        [
          ['robin', :failed, "no state for job #{job}"],
          ['wren', :launched, 'job2']
        ]
      )
    end
  end
end
