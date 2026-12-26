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

    let(:settled) do
      [
        ['robin', :failed, "no state for job #{job}"],
        ['wren', :launched, 'job2']
      ]
    end

    it 'settles the failed dude with its line and the other as launched' do
      expect(sut.call).to eq settled
    end
  end

  context 'when the dude has no session id' do
    let(:targets) { [['otter', nil, folder]] }

    before do
      stub(Dude::Dudes::Sleep::Revive).new({}) { revive }
      stub(revive).call { {} }
      stub(revive).failed { {} }
    end

    let(:revive) { Object.new }

    it 'fails the dude with the no session line' do
      expect(sut.call).to eq [['otter', :failed, 'no session: otter']]
    end

    it 'wakes no claude for it' do
      dont_allow(Dude::Dudes::Sleep::Wake).new
      sut.call
    end
  end

  context 'when the launch does not come up in time' do
    let(:targets) { [['otter', session, folder]] }
    let(:wake) { Object.new }
    let(:revive) { Object.new }

    before do
      stub(Dude::Dudes::Sleep::Wake).new('otter', session, folder) { wake }
      stub(wake).call { job }
      stub(Dude::Dudes::Sleep::Revive).new({ 'otter' => job }) { revive }
      stub(revive).call { { 'otter' => 'no job' } }
      stub(revive).failed { {} }
    end

    it 'fails the dude with the time limit and its state' do
      expect(sut.call)
        .to eq [['otter', :failed, 'otter: not live after 60 s, state no job']]
    end
  end

  context 'when the wake of the dude fails' do
    let(:targets) { [['otter', session, folder]] }
    let(:wake) { Object.new }
    let(:revive) { Object.new }

    before do
      stub(Dude::Dudes::Sleep::Wake).new('otter', session, folder) { wake }
      stub(wake).call { raise Dude::Dudes::Claude::Failed, 'no room' }
      stub(Dude::Dudes::Sleep::Revive).new({}) { revive }
      stub(revive).call { {} }
      stub(revive).failed { {} }
    end

    it 'fails the dude with its name and the error' do
      expect(sut.call).to eq [['otter', :failed, 'otter: no room']]
    end
  end

  context 'when the dude has a parked row and no live job' do
    let(:targets) { [['otter', session, folder]] }
    let(:wake) { Object.new }

    before do
      stub(parked).read do
        { 'otter' => { 'id' => session, 'cwd' => folder, 'job' => job } }
      end
      stub(Dude::Dudes::Sleep::Wake).new('otter', session, folder) { wake }
      mock(wake).call { false }
      stub(Dude::Dudes::Sleep::Revive).new({}) { revive }
      stub(revive).call { {} }
      stub(revive).failed { {} }
      dont_allow(Dude::Dudes::Claude).run
    end

    let(:revive) { Object.new }

    it 'wakes it through Wake only and reports it as on' do
      expect(sut.call).to eq [['otter', :on, false]]
    end
  end
end
