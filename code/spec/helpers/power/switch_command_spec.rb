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
  let(:text) { '' }
  let(:said) { output(text).to_stdout }
  let(:quit) { an_object_having_attributes(class: SystemExit, status: 1) }
  let(:exit_with) { raise_error(quit).and output(text).to_stdout }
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
    let(:refusal) { raise_error(Dude::Refusal, 'failed: off needs a name') }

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
      let(:text) { "off: otter\n" }

      before { mock(parked).call { |&block| block.call } }

      it('stops the dude and prints it') { run_off.to said }
    end

    context 'when the dude is not live' do
      let(:stopped) { nil }
      let(:text) { "otter is off already\n" }

      before { dont_allow(parked).call }

      it('says it is off already') { run_off.to said }
    end

    context 'when the dude of the caller is in the set' do
      let(:dudes) { [otter, gull] }

      before do
        mock(parked).call { |&block| block.call }.ordered
        mock($stdout).puts('off: otter').ordered
        mock(gull_parked).call { |&block| block.call }.ordered
        mock($stdout).puts('off: gull').ordered
        mock($stdout).flush.ordered
      end

      it('prints the caller line and flushes before its stop') { sut.off }
    end

    context 'when the caller is off already' do
      let(:dudes) { [gull] }
      let(:stopped) { nil }
      let(:text) { "gull is off already\n" }

      before { dont_allow(gull_parked).call }

      it('says it is off already, as for any other dude') { run_off.to said }
    end

    context 'when the caller has no job' do
      let(:dudes) { [gull] }
      let(:text) { "failed: gull: no job\n" }
      let(:gull_parked) { failing }

      before { stub(failing).call { raise oops, 'no job' } }

      it('prints only the failure and exits 1') { run_off.to exit_with }
    end

    context 'when the stop of one dude fails' do
      let(:dudes) { [gull, otter] }
      let(:text) { "failed: gull: no room\noff: otter\n" }
      let(:gull_parked) { failing }

      before do
        mock(failing).call { raise oops, 'no room' }.ordered
        mock(parked).call { |&block| block.call }.ordered
      end

      it('prints the failure and stops the rest') { run_off.to exit_with }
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
      let(:text) { "on: otter\n" }

      before { launch({ 'otter' => 'job1' }) }

      it('wakes the dude, waits and prints it') { run_on.to said }
    end

    context 'when the dude is live' do
      let(:woken) { false }
      let(:text) { "otter is on already\n" }

      before { launch({}) }

      it('says it is on already and waits for nothing') { run_on.to said }
    end

    context 'when the job of the dude has no state' do
      let(:failed) { { 'otter' => 'the session did not start' } }
      let(:text) { "failed: the session did not start\n" }

      before { launch({ 'otter' => 'job1' }) }

      it('prints only the failure line and exits 1') { run_on.to exit_with }
    end

    context 'when the dude does not come up in time' do
      let(:revived) { { 'otter' => 'idle' } }
      let(:text) { "failed: otter: not live after 60 s, state idle\n" }

      before { launch({ 'otter' => 'job1' }) }

      it('prints the state of the dude and exits 1') { run_on.to exit_with }
    end

    context 'when the dude has no session id' do
      let(:dudes) do
        [Dude::Helpers::Target::MoveTarget.new('otter', nil, 'plum')]
      end
      let(:text) { "failed: no session: otter\n" }

      before do
        dont_allow(wakes).new
        mock(revives).new({}) { revive }.ordered
      end

      it('names the dude with no session and exits 1') { run_on.to exit_with }
    end

    context 'when the dude has no dom' do
      let(:dudes) do
        [Dude::Helpers::Target::MoveTarget.new('otter', 's1', nil)]
      end
      let(:text) { "failed: otter: no folder\n" }

      before do
        stub(starts).of('otter', nil, registry) { nil }
        stub(wakes).new('otter', 's1', nil) { failing }
        stub(failing).call { raise oops, 'no folder' }
        mock(revives).new({}) { revive }.ordered
      end

      it('prints the failure and exits 1') { run_on.to exit_with }
    end

    context 'when the wake of one dude fails' do
      let(:dudes) { [gull, otter] }
      let(:text) { "failed: gull: no room\non: otter\n" }

      before do
        stub(starts).of('gull', 'plum', registry) { folder }
        stub(wakes).new('gull', 'g1', folder) { failing }
        stub(failing).call { raise oops, 'no room' }
        launch({ 'otter' => 'job1' })
      end

      it('prints the failure, waits for the rest') { run_on.to exit_with }
    end

    context 'when the gate refuses the dude' do
      let(:reason) { 'only dew talks to otter, send it to dew' }
      let(:text) { "failed: #{reason}\n" }

      before do
        stub(Dude::Dudes::Talk::Gate).check('otter', nil, registry) { reason }
        dont_allow(wakes).new
        mock(revives).new({}) { revive }.ordered
      end

      it('prints the refusal and wakes nothing') { run_on.to exit_with }
    end

    context 'when the gate refuses one of two dudes' do
      let(:dudes) { [gull, otter] }
      let(:reason) { 'only dew talks to gull, send it to dew' }
      let(:text) { "failed: #{reason}\non: otter\n" }

      before do
        stub(Dude::Dudes::Talk::Gate).check('gull', nil, registry) { reason }
        dont_allow(wakes).new('gull', 'g1', folder)
        launch({ 'otter' => 'job1' })
      end

      it('prints the refusal and wakes the rest') { run_on.to exit_with }
    end
  end
end
