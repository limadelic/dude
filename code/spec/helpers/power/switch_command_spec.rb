require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/power/switch_command'

describe Dude::Helpers::Power::SwitchCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[@ otter off] }
  let(:registry) { Object.new }
  let(:targets) { Object.new }
  let(:parked) { Object.new }
  let(:gull_parked) { Object.new }
  let(:wake) { Object.new }
  let(:revive) { Object.new }
  let(:failing) { Object.new }
  let(:caller_id) { nil }
  let(:otter) { Dude::Helpers::Target::MoveTarget.new('otter', 's1', 'plum') }
  let(:gull) { Dude::Helpers::Target::MoveTarget.new('gull', 'g1', 'plum') }
  let(:dudes) { [otter] }
  let(:folder) { '/fixture/plum' }
  let(:stopped) { "stopped\n" }
  let(:woken) { 'job1' }
  let(:revived) { {} }
  let(:failed) { {} }
  let(:quit) { an_object_having_attributes(class: SystemExit, status: 1) }
  let(:oops) { Dude::Dudes::Claude::Failed }
  let(:starts) { Dude::Dudes::Birth::StartFolder }
  let(:wakes) { Dude::Dudes::Sleep::Wake }
  let(:revives) { Dude::Dudes::Sleep::Revive }

  def run_off = expect { sut.off }

  def run_on = expect { sut.on }

  def launch(launches)
    mock(wakes).new('otter', 's1', folder) { wake }.ordered
    mock(wake).call { woken }
    mock(revives).new(launches) { revive }.ordered
  end

  before do
    stub(ENV).[]('CLAUDE_CODE_SESSION_ID') { caller_id }
    stub(Dude::Helpers::Target::Targets).new(words, registry) { targets }
    stub(targets).call { dudes }
  end

  context 'when the set is everybody' do
    let(:words) { %w[* off] }

    before do
      dont_allow(Dude::Dudes::Sleep::Park).new
      dont_allow(wakes).new
      dont_allow(revives).new
    end

    it('refuses off and stops nothing') { run_off.to raise_error(SystemExit) }

    it('refuses on and launches nothing') { run_on.to raise_error(SystemExit) }
  end

  context 'when off has no filter' do
    let(:words) { %w[off] }
    let(:refusal) { raise_error(Dude::Refusal, 'off needs a name') }

    it('refuses with the name needed') { expect { sut.targets }.to refusal }
  end

  describe '#off' do
    let(:caller_id) { 'g1' }

    before do
      stub(Dude::Dudes::Sleep::Park).new('otter', 's1') { parked }
      stub(Dude::Dudes::Sleep::Park).new('gull', 'g1') { gull_parked }
      stub(parked).live? { stopped }
      stub(gull_parked).live? { stopped }
    end

    context 'when the dude is live' do
      before do
        mock(parked).call { |&block| block.call }
        mock(terminal).puts('off: otter')
      end

      it('stops the dude and prints it') { sut.off }
    end

    context 'when the dude is not live' do
      let(:stopped) { nil }

      before do
        dont_allow(parked).call
        mock(terminal).puts('otter is off already')
      end

      it('says it is off already') { sut.off }
    end

    context 'when the dude of the caller is in the set' do
      let(:dudes) { [otter, gull] }

      before do
        mock(parked).call { |&block| block.call }.ordered
        mock(terminal).puts('off: otter').ordered
        mock(gull_parked).call { |&block| block.call }.ordered
        mock(terminal).puts('off: gull').ordered
        mock(terminal).flush.ordered
      end

      it('prints the caller line and flushes before its stop') { sut.off }
    end

    context 'when the caller is off already' do
      let(:dudes) { [gull] }
      let(:stopped) { nil }

      before do
        dont_allow(gull_parked).call
        mock(terminal).puts('gull is off already')
      end

      it('says it is off already, as for any other dude') { sut.off }
    end

    context 'when the caller has no job' do
      let(:dudes) { [gull] }
      let(:gull_parked) { failing }

      before do
        stub(failing).call { raise oops, 'no job' }
        mock(terminal).puts('gull: no job')
      end

      it('prints only the failure and exits 1') { run_off.to raise_error(quit) }
    end

    context 'when the stop of one dude fails' do
      let(:dudes) { [gull, otter] }
      let(:gull_parked) { failing }

      before do
        mock(failing).call { raise oops, 'no room' }.ordered
        mock(terminal).puts('gull: no room').ordered
        mock(parked).call { |&block| block.call }.ordered
        mock(terminal).puts('off: otter').ordered
      end

      it('prints the failure and stops the rest') do
        run_off.to raise_error(quit)
      end
    end
  end

  describe '#on' do
    let(:words) { %w[@ otter on] }

    before do
      stub(Dude::Dudes::Talk::Gate).check.with_any_args { nil }
      stub(starts).of('otter', 'plum', registry) { folder }
      stub(revive).failed { failed }
      mock(revive).call { revived }
    end

    context 'when the dude is off' do
      before do
        launch({ 'otter' => 'job1' })
        mock(terminal).puts('on: otter')
      end

      it('wakes the dude, waits and prints it') { sut.on }
    end

    context 'when the dude is live' do
      let(:woken) { false }

      before do
        launch({})
        mock(terminal).puts('otter is on already')
      end

      it('says it is on already and waits for nothing') { sut.on }
    end

    context 'when the job of the dude has no state' do
      let(:failed) { { 'otter' => 'the session did not start' } }

      before do
        launch({ 'otter' => 'job1' })
        mock(terminal).puts('the session did not start')
      end

      it('prints only the failure line and exits 1') do
        run_on.to raise_error(quit)
      end
    end

    context 'when the dude does not come up in time' do
      let(:revived) { { 'otter' => 'idle' } }

      before do
        launch({ 'otter' => 'job1' })
        mock(terminal).puts('otter: not live after 60 s, state idle')
      end

      it('prints the state of the dude and exits 1') do
        run_on.to raise_error(quit)
      end
    end

    context 'when the dude has no session id' do
      let(:dudes) do
        [Dude::Helpers::Target::MoveTarget.new('otter', nil, 'plum')]
      end

      before do
        dont_allow(wakes).new
        mock(revives).new({}) { revive }.ordered
        mock(terminal).puts('otter has no session')
      end

      it('names the dude with no session and exits 1') do
        run_on.to raise_error(quit)
      end
    end

    context 'when the dude has no dom' do
      let(:dudes) do
        [Dude::Helpers::Target::MoveTarget.new('otter', 's1', nil)]
      end

      before do
        stub(starts).of('otter', nil, registry) { nil }
        stub(wakes).new('otter', 's1', nil) { failing }
        stub(failing).call { raise oops, 'no folder' }
        mock(revives).new({}) { revive }.ordered
        mock(terminal).puts('otter: no folder')
      end

      it('prints the failure and exits 1') { run_on.to raise_error(quit) }
    end

    context 'when the wake of one dude fails' do
      let(:dudes) { [gull, otter] }

      before do
        stub(starts).of('gull', 'plum', registry) { folder }
        stub(wakes).new('gull', 'g1', folder) { failing }
        stub(failing).call { raise oops, 'no room' }
        launch({ 'otter' => 'job1' })
        mock(terminal).puts('gull: no room').ordered
        mock(terminal).puts('on: otter').ordered
      end

      it('prints the failure, waits for the rest') do
        run_on.to raise_error(quit)
      end
    end

    context 'when the gate refuses the dude' do
      let(:reason) { 'only dew talks to otter, send it to dew' }

      before do
        stub(Dude::Dudes::Talk::Gate).check('otter', nil, registry) { reason }
        dont_allow(wakes).new
        mock(revives).new({}) { revive }.ordered
        mock(terminal).puts(reason)
      end

      it('prints the refusal and wakes nothing') { run_on.to raise_error(quit) }
    end

    context 'when the gate refuses one of two dudes' do
      let(:dudes) { [gull, otter] }
      let(:reason) { 'only dew talks to gull, send it to dew' }

      before do
        stub(Dude::Dudes::Talk::Gate).check('gull', nil, registry) { reason }
        dont_allow(wakes).new('gull', 'g1', folder)
        launch({ 'otter' => 'job1' })
        mock(terminal).puts(reason).ordered
        mock(terminal).puts('on: otter').ordered
      end

      it('prints the refusal and wakes the rest') do
        run_on.to raise_error(quit)
      end
    end
  end
end
