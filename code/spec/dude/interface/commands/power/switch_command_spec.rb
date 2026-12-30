require_relative '../../../../spec_helper'
require_relative(
  '../../../../../lib/dude/interface/commands/power/switch_command'
)

module Dude
  module Interface
    module Commands
      module Power
        describe SwitchCommand do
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
          let(:otter) { Dudes::Moves::MoveTarget.new('otter', 's1', 'plum') }
          let(:gull) { Dudes::Moves::MoveTarget.new('gull', 'g1', 'plum') }
          let(:dudes) { [otter] }
          let(:folder) { '/fixture/plum' }
          let(:stopped) { "stopped\n" }
          let(:woken) { 'job1' }
          let(:revived) { {} }
          let(:failed) { {} }
          let(:quit) do
            an_object_having_attributes(class: SystemExit, status: 1)
          end
          let(:selection) { Object.new }

          def run_off = expect { sut.off }

          def run_on = expect { sut.on }

          def launch(launches)
            mock(Dudes::Sleep::Wake).new('otter', 's1', folder) { wake }.ordered
            mock(wake).call { woken }
            mock(Dudes::Sleep::Revive).new(launches) { revive }.ordered
          end

          before do
            stub(Env).session { caller_id }
            stub(Target::Targets).new.with_any_args { targets }
            stub(targets).call { dudes }
            stub(Target::Selection).new(words, registry) { selection }
            stub(selection).gone_named? { false }
          end

          context 'when the set is everybody' do
            let(:words) { %w[* off] }

            before do
              dont_allow(Dudes::Sleep::Park).new
              dont_allow(Dudes::Sleep::Wake).new
              dont_allow(Dudes::Sleep::Revive).new
            end

            it('refuses off and stops nothing') do
              run_off.to raise_error(SystemExit)
            end

            it('refuses on and launches nothing') do
              run_on.to raise_error(SystemExit)
            end
          end

          describe '#off' do
            let(:caller_id) { 'g1' }

            before do
              stub(Dudes::Sleep::Park).new('otter', 's1') { parked }
              stub(Dudes::Sleep::Park).new('gull', 'g1') { gull_parked }
              stub(parked).live? { stopped }
              stub(gull_parked).live? { stopped }
            end

            context 'when the dude is live' do
              before do
                mock(parked).call { |&block| block.call }
                mock(Terminal).puts('off: otter')
              end

              it('stops the dude and prints it') { sut.off }
            end

            context 'when the dude is not live' do
              let(:stopped) { nil }

              before do
                dont_allow(parked).call
                mock(parked).shelve
                mock(Terminal).puts('otter is off already')
              end

              it('says it is off already') { sut.off }
            end

            context 'when the dude of the caller is in the set' do
              let(:dudes) { [otter, gull] }

              before do
                mock(parked).call { |&block| block.call }.ordered
                mock(Terminal).puts('off: otter').ordered
                mock(gull_parked).call { |&block| block.call }.ordered
                mock(Terminal).puts('off: gull').ordered
                mock(Terminal).flush.ordered
              end

              it('prints the caller line and flushes before stop') { sut.off }
            end

            context 'when the caller is off already' do
              let(:dudes) { [gull] }
              let(:stopped) { nil }

              before do
                dont_allow(gull_parked).call
                dont_allow(gull_parked).shelve
                mock(Terminal).puts('gull is off already')
              end

              it('says it is off already, as for any other dude') { sut.off }
            end

            context 'when the caller has no job' do
              let(:dudes) { [gull] }
              let(:gull_parked) { failing }

              before do
                stub(failing).call { raise Claude::Failure::Failed, 'no job' }
                mock(Terminal).puts('gull: no job')
              end

              it('prints the failure and exits 1') do
                run_off.to raise_error(quit)
              end
            end

            context 'when the stop of one dude fails' do
              let(:dudes) { [gull, otter] }
              let(:gull_parked) { failing }

              before do
                mock(failing).call do
                  raise Claude::Failure::Failed, 'no room'
                end.ordered
                mock(Terminal).puts('gull: no room').ordered
                mock(parked).call { |&block| block.call }.ordered
                mock(Terminal).puts('off: otter').ordered
              end

              it('prints the failure and stops the rest') do
                run_off.to raise_error(quit)
              end
            end
          end

          describe '#targets with dudes from outside' do
            let(:sut) { described_class.new(words, registry, dudes: %w[gull]) }

            before do
              mock(Target::Targets).new(
                words, registry, takeover: true, leave_out: true,
                dudes: %w[gull]
              ) { targets }
            end

            it('gives dudes to the targets') { sut.targets(leave_out: true) }
          end

          describe '#on when the dude is removed' do
            let(:words) { %w[otter on] }
            let(:restore) { Object.new }

            before do
              stub(selection).gone_named? { true }
              stub(RestoreCommand).new(%w[otter on], registry) { restore }
              mock(restore).call
              dont_allow(Dudes::Sleep::Wake).new
            end

            it('brings the dude back as -rm does') { sut.on }
          end

          describe '#on' do
            let(:words) { %w[@ otter on] }

            before do
              stub(Dudes::Talk::Gate).check.with_any_args { nil }
              stub(Dudes::Birth::StartFolder).of('otter', 'plum', registry) {
                folder
              }
              stub(revive).failed { failed }
              mock(revive).call { revived }
            end

            context 'when the dude is off' do
              before do
                launch({ 'otter' => 'job1' })
                mock(Terminal).puts('on: otter')
              end

              it('wakes the dude, waits and prints it') { sut.on }
            end

            context 'when the dude is live' do
              let(:woken) { false }

              before do
                launch({})
                mock(Terminal).puts('otter is on already')
              end

              it('says it is on already and waits for nothing') { sut.on }
            end

            context 'when the job of the dude has no state' do
              let(:failed) { { 'otter' => 'the session did not start' } }

              before do
                launch({ 'otter' => 'job1' })
                mock(Terminal).puts('the session did not start')
              end

              it('prints only the failure line and exits 1') do
                run_on.to raise_error(quit)
              end
            end

            context 'when the dude does not come up in time' do
              let(:revived) { { 'otter' => 'idle' } }

              before do
                launch({ 'otter' => 'job1' })
                mock(Terminal).puts('otter: not live after 60 s, state idle')
              end

              it('prints the state of the dude and exits 1') do
                run_on.to raise_error(quit)
              end
            end

            context 'when the dude has no session id' do
              let(:dudes) do
                [Dudes::Moves::MoveTarget.new('otter', nil, 'plum')]
              end

              before do
                dont_allow(Dudes::Sleep::Wake).new
                mock(Dudes::Sleep::Revive).new({}) { revive }.ordered
                mock(Terminal).puts('otter has no session')
              end

              it('names the dude with no session and exits 1') do
                run_on.to raise_error(quit)
              end
            end

            context 'when the dude has no dom' do
              let(:dudes) do
                [Dudes::Moves::MoveTarget.new('otter', 's1', nil)]
              end

              before do
                stub(Dudes::Birth::StartFolder)
                  .of('otter', nil, registry) { nil }
                stub(Dudes::Sleep::Wake).new('otter', 's1', nil) { failing }
                stub(failing)
                  .call { raise Claude::Failure::Failed, 'no folder' }
                mock(Dudes::Sleep::Revive).new({}) { revive }.ordered
                mock(Terminal).puts('otter: no folder')
              end

              it('prints the failure, exits 1') { run_on.to raise_error(quit) }
            end

            context 'when the wake of one dude fails' do
              let(:dudes) { [gull, otter] }

              before do
                stub(Dudes::Birth::StartFolder).of('gull', 'plum', registry) {
                  folder
                }
                stub(Dudes::Sleep::Wake).new('gull', 'g1', folder) { failing }
                stub(failing).call { raise Claude::Failure::Failed, 'no room' }
                launch({ 'otter' => 'job1' })
                mock(Terminal).puts('gull: no room').ordered
                mock(Terminal).puts('on: otter').ordered
              end

              it('prints the failure, waits for the rest') do
                run_on.to raise_error(quit)
              end
            end

            context 'when the gate refuses the dude' do
              let(:reason) { 'only dew talks to otter, send it to dew' }

              before do
                stub(Dudes::Talk::Gate).check('otter', nil, registry) { reason }
                dont_allow(Dudes::Sleep::Wake).new
                mock(Dudes::Sleep::Revive).new({}) { revive }.ordered
                mock(Terminal).puts(reason)
              end

              it('prints the refusal and wakes nothing') do
                run_on.to raise_error(quit)
              end
            end

            context 'when the gate refuses one of two dudes' do
              let(:dudes) { [gull, otter] }
              let(:reason) { 'only dew talks to gull, send it to dew' }

              before do
                stub(Dudes::Talk::Gate).check('gull', nil, registry) { reason }
                dont_allow(Dudes::Sleep::Wake).new('gull', 'g1', folder)
                launch({ 'otter' => 'job1' })
                mock(Terminal).puts(reason).ordered
                mock(Terminal).puts('on: otter').ordered
              end

              it('prints the refusal and wakes the rest') do
                run_on.to raise_error(quit)
              end
            end
          end
        end
      end
    end
  end
end
