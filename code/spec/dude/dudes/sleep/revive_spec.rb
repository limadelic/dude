require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/sleep/revive'

describe Dude::Dudes::Sleep::Revive do
  include RR::DSL

  subject(:result) { sut.call }

  let(:sut) do
    described_class.new(launches, parked: parked, agents: agents, clock: clock)
  end
  let(:launches) { { 'robin' => job } }
  let(:job) { '1a2b3c4d' }
  let(:parked) { Object.new }
  let(:agents) { Object.new }
  let(:restore) { Object.new }
  let(:live) { [{ 'id' => job, 'pid' => 4242 }] }
  let(:idle) { [{ 'id' => job, 'state' => 'idle' }] }

  context 'when the session comes up at the third look' do
    before do
      stub(clock).now { Time.at(0) }
      mock(agents).rows { [] }.times(2)
      mock(agents).rows { live }
      mock(clock).pause(0.5).times(2)
      mock(Dude::Dudes::Sleep::Restore).new('robin', job, parked) { restore }
      mock(restore).call
    end

    it('restores the dude that came up') { expect(result).to eq({}) }
  end

  context 'when the state of the dude that came up is not there' do
    subject(:failed) do
      sut.call
      sut.failed
    end

    before do
      mock(clock).now { Time.at(0) }
      mock(agents).rows { live }
      mock(Dude::Dudes::Sleep::Restore).new('robin', job, parked) { restore }
      mock(restore).call { raise Dude::Dudes::Claude::NoState, no_state }
    end

    let(:no_state) { 'the session did not start' }

    it('fails the dude') { expect(failed).to eq('robin' => no_state) }

    context 'when the next run starts' do
      subject(:next_failed) do
        failed
        described_class.new({}, parked:, agents:, clock:).failed
      end

      it('starts with no failed dude') { expect(next_failed).to eq({}) }
    end
  end

  context 'when two dudes come up and only one has no state' do
    subject(:failed) do
      sut.call
      sut.failed
    end

    let(:launches) { { 'robin' => job, 'wren' => '5e6f7a8b' } }
    let(:live) do
      [{ 'id' => job, 'pid' => 4242 }, { 'id' => '5e6f7a8b', 'pid' => 4243 }]
    end
    let(:wren) { Object.new }

    before do
      mock(clock).now { Time.at(0) }
      mock(agents).rows { live }
      mock(Dude::Dudes::Sleep::Restore).new('robin', job, parked) { restore }
      mock(restore).call { raise Dude::Dudes::Claude::NoState, no_state }
      mock(Dude::Dudes::Sleep::Restore).new('wren', '5e6f7a8b', parked) { wren }
      mock(wren).call
    end

    let(:no_state) { 'the session did not start' }
    let(:expected) { { 'robin' => no_state } }

    it('fails only the one with no state') { expect(failed).to eq(expected) }
  end

  context 'when no session comes up in 60 s' do
    let(:states) { { 'robin' => 'idle' } }

    before do
      mock(clock).now { Time.at(0) }
      mock(clock).now { Time.at(59.5) }
      mock(clock).now { Time.at(60) }
      mock(agents).rows { [{ 'id' => job }] }.times(2)
      stub(agents).rows('--all') { idle }
      mock(clock).pause(0.5)
      dont_allow(Dude::Dudes::Sleep::Restore).new
    end

    it('returns the state of the dude') { expect(result).to eq(states) }

    context 'when two dudes are launched' do
      let(:launches) { { 'robin' => job, 'wren' => '5e6f7a8b' } }
      let(:states) { { 'robin' => 'idle', 'wren' => 'no session' } }

      it('returns the state of each') { expect(result).to eq(states) }
    end
  end

  context 'when parked and agents are not given' do
    let(:sut) { described_class.new(launches) }

    before do
      mock(Dude::Dudes::Sleep::Parked).new { parked }
      mock(Dude::Loops::Agents).new { agents }
      mock(agents).rows { live }
      mock(Dude::Dudes::Sleep::Restore).new('robin', job, parked) { restore }
      mock(restore).call
    end

    it('reads the parked file and agents') { expect(result).to eq({}) }
  end

  context 'when no clock is given' do
    let(:sut) { described_class.new(launches, parked:, agents:) }

    before do
      mock(Dude::Clock).now { Time.at(0) }
      mock(agents).rows { live }
      mock(Dude::Dudes::Sleep::Restore).new('robin', job, parked) { restore }
      mock(restore).call
    end

    it('reads the time now as the clock') { expect(result).to eq({}) }
  end

  context 'when no clock is given and the first look is empty' do
    let(:sut) { described_class.new(launches, parked:, agents:) }

    before do
      stub(Dude::Clock).now { Time.at(0) }
      mock(agents).rows { [] }
      mock(agents).rows { live }
      mock(Dude::Clock).pause(0.5)
      mock(Dude::Dudes::Sleep::Restore).new('robin', job, parked) { restore }
      mock(restore).call
    end

    it('sleeps half a second between the looks') { expect(result).to eq({}) }
  end

  context 'when nothing is launched' do
    let(:launches) { {} }

    before { dont_allow(agents).rows }

    it('looks at nothing and returns nothing') { expect(result).to eq({}) }
  end
end
