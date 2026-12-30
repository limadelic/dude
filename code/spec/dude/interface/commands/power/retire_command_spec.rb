require_relative '../../../../spec_helper'
require_relative(
  '../../../../../lib/dude/interface/commands/power/retire_command'
)

module Dude
  module Interface
    module Commands
      module Power
        describe RetireCommand do
          let(:sut) { described_class.new(words, registry) }
          let(:words) { %w[@ otter] }
          let(:registry) { Object.new }
          let(:targets) { Object.new }
          let(:retirement) { Object.new }
          let(:park) { Object.new }
          let(:writer) { Object.new }
          let(:out) { Object.new }
          let(:parked) { Object.new }
          let(:struck) { Object.new }
          let(:otter) { Dudes::Moves::MoveTarget.new('otter', 'o1', 'plum') }
          let(:dudes) { [otter] }
          let(:gull) { Dudes::Moves::MoveTarget.new('gull', 'g1', 'plum') }
          let(:gull_park) { Object.new }
          let(:fork) { 'otter ⑂ fig' }

          def remove
            sut.remove
          rescue SystemExit => e
            raise "unexpected exit #{e.status}"
          end

          def exit_status
            sut.remove
            nil
          rescue SystemExit => e
            e.status
          end

          before do
            stub(Dudes::Roster).new { writer }
            stub(Dudes::Sleep::Trash::Out).new(*[anything] * 5) { out }
            stub(Dudes::Sleep::Parked).new { parked }
            stub(DropStruck).new(words, registry) { struck }
            stub(out).put
            stub(parked).read { {} }
            stub(parked).forget
            stub(writer).row { nil }
            stub(writer).drop
          end

          describe '#remove' do
            context 'when the set is every dude' do
              let(:words) { %w[all] }
              let(:refusal) { 'rm takes one dude at a time: name one' }

              before { dont_allow(Target::Targets).new }

              it 'refuses it and takes nothing out' do
                expect { sut.remove }.to raise_error(Refusal, refusal)
              end
            end

            context 'when the struck dudes are all taken out' do
              before do
                stub(struck).call { ['walter'] }
                dont_allow(Target::Targets).new
                mock(Terminal).puts('removed: walter')
              end

              it 'prints the struck dude and takes nothing more out' do
                remove
              end
            end

            context 'when no dude is struck' do
              before do
                stub(struck).call
                stub(Target::Targets).new(words, registry) { targets }
              end

              context 'when the dude is parked and marked' do
                before do
                  stub(targets).call { dudes }
                  stub(Dudes::Sleep::Park)
                    .new('otter', 'o1', dead: true) { park }
                  mock(park).call.ordered
                  mock(writer).drop('dudes', 'otter').ordered
                  mock(Terminal).puts('removed: otter').ordered
                end

                it 'parks the dude, then marks it, then prints it' do
                  remove
                end
              end

              context 'when the dude is parked dead' do
                before do
                  stub(targets).call { dudes }
                  mock(Dudes::Sleep::Park)
                    .new('otter', 'o1', dead: true) { park }
                  stub(park).call
                  stub(writer).drop
                  mock(Terminal).puts('removed: otter')
                end

                it 'parks the dude dead' do
                  remove
                end
              end

              context 'when the dude is marked in the dudes group' do
                before do
                  stub(targets).call { dudes }
                  stub(Dudes::Sleep::Park)
                    .new('otter', 'o1', dead: true) { park }
                  stub(park).call
                  mock(writer).drop('dudes', 'otter')
                  mock(Terminal).puts('removed: otter')
                end

                it 'marks the dude by its own id and prints it' do
                  remove
                end
              end

              context 'when the park finds no live row' do
                before do
                  stub(targets).call { dudes }
                  stub(Dudes::Sleep::Park)
                    .new('otter', 'o1', dead: true) { park }
                  stub(park).call { nil }
                  mock(writer).drop('dudes', 'otter')
                  mock(Terminal).puts('removed: otter')
                end

                it 'marks the dude and prints it' do
                  remove
                end
              end

              context 'when the fork has no id' do
                let(:kit) { 'otter ⑂ kit' }
                let(:dudes) do
                  [Dudes::Moves::MoveTarget.new(kit, nil, 'plum')]
                end

                before do
                  stub(targets).call { dudes }
                  mock(Dudes::Sleep::Park).new(kit, nil, dead: true) { park }
                  stub(park).call
                  mock(writer).drop('dudes', kit)
                  mock(Terminal).puts('removed: otter ⑂ kit')
                end

                it 'marks the fork removed and prints it' do
                  remove
                end
              end

              context 'when the dom of the dude is gone' do
                before do
                  stub(targets).call { dudes }
                  stub(Dudes::Sleep::Park)
                    .new('otter', 'o1', dead: true) { park }
                  stub(park).call
                  stub(writer).drop
                  stub(registry).doms { {} }
                  mock(Terminal).puts('removed: otter')
                end

                it 'removes the dude' do
                  remove
                end
              end

              context 'when the set is empty' do
                let(:dudes) { [] }

                before do
                  stub(targets).call { dudes }
                  dont_allow(writer).drop
                  dont_allow(Terminal).puts
                end

                it 'prints nothing' do
                  remove
                end
              end

              context 'when the dude has a live fork' do
                before do
                  stub(targets).call { dudes }
                  stub(Dudes::Sleep::Park)
                    .new('otter', 'o1', dead: true) { park }
                  stub(park).call
                  stub(writer).drop
                  stub(registry).roster { { fork => { 'id' => 'd1' } } }
                  dont_allow(Dudes::Sleep::Park).new(fork, anything, anything)
                  dont_allow(writer).drop('dudes', fork)
                  mock(Terminal).puts('removed: otter')
                end

                it 'parks and marks only the named dude' do
                  remove
                end
              end

              context 'when the park of the dude fails' do
                let(:dudes) { [otter, gull] }

                before do
                  stub(targets).call { dudes }
                  stub(Dudes::Sleep::Park)
                    .new('otter', 'o1', dead: true) { park }
                  stub(park).call { raise Claude::Failure::Failed, 'no room' }
                  stub(Dudes::Sleep::Park).new('gull', 'g1', dead: true) do
                    gull_park
                  end
                  stub(gull_park).call
                  stub(writer).drop
                  mock(Terminal).puts('otter: no room').ordered
                  mock(Terminal).puts('removed: gull').ordered
                end

                context 'when it marks the failed dude' do
                  before { mock(writer).drop('dudes', 'otter') }

                  it 'marks the failed dude' do
                    exit_status
                  end
                end

                context 'when it gives the next dude its turn' do
                  before { mock(writer).drop('dudes', 'gull') }

                  it 'prints the failure, then the next dude' do
                    exit_status
                  end
                end

                it 'exits 1 at the end' do
                  expect(exit_status).to eq 1
                end
              end

              context 'when the park of the dude is busy' do
                let(:busy) { 'otter is busy, try again when the work is done' }

                before do
                  stub(targets).call { dudes }
                  stub(Dudes::Sleep::Park)
                    .new('otter', 'o1', dead: true) { park }
                  stub(park).call { raise Claude::Failure::Busy, busy }
                  dont_allow(writer).drop
                  mock(Terminal).puts(busy)
                end

                it 'does not mark the dude' do
                  exit_status
                end

                it 'prints the failure' do
                  exit_status
                end

                it 'exits 1' do
                  expect(exit_status).to eq 1
                end
              end

              context 'when the only filter is the dom' do
                let(:words) { %w[dom plum rm] }

                before do
                  stub(targets).call { dudes }
                  stub(Dudes::Dom::Retirement).new('plum', registry) do
                    retirement
                  end
                end

                context 'when the dom has dudes' do
                  before do
                    stub(Dudes::Sleep::Park).new('otter', 'o1', dead: true) do
                      park
                    end
                    mock(retirement).remove.ordered
                    mock(park).call.ordered
                    mock(writer).drop('dudes', 'otter').ordered
                    mock(Terminal).puts('removed: otter').ordered
                  end

                  it 'marks the dom before the dudes' do
                    remove
                  end
                end

                context 'when the dom has no dudes' do
                  let(:dudes) { [] }

                  before do
                    mock(retirement).remove
                    dont_allow(Terminal).puts
                  end

                  it 'marks the dom only' do
                    remove
                  end
                end
              end

              context 'when the words name a dude and no dom' do
                let(:words) { %w[otter rm] }

                before do
                  stub(targets).call { dudes }
                  stub(Dudes::Sleep::Park)
                    .new('otter', 'o1', dead: true) { park }
                  stub(park).call
                  dont_allow(Dudes::Dom::Retirement).new
                  mock(writer).drop('dudes', 'otter')
                  mock(Terminal).puts('removed: otter')
                end

                it 'removes the dude and leaves the dom row as it is' do
                  remove
                end
              end

              context 'when the dom comes with another filter' do
                let(:words) { %w[dom plum forks rm] }

                before do
                  stub(targets).call { dudes }
                  stub(Dudes::Sleep::Park)
                    .new('otter', 'o1', dead: true) { park }
                  stub(park).call
                  dont_allow(Dudes::Dom::Retirement).new
                  mock(writer).drop('dudes', 'otter')
                  mock(Terminal).puts('removed: otter')
                end

                it 'removes the dude and leaves the dom row as it is' do
                  remove
                end
              end

              context 'when the dom is taken out by a minus' do
                let(:words) { %w[-dom plum rm] }

                before do
                  stub(targets).call { dudes }
                  stub(Dudes::Sleep::Park)
                    .new('otter', 'o1', dead: true) { park }
                  stub(park).call
                  dont_allow(Dudes::Dom::Retirement).new
                  mock(writer).drop('dudes', 'otter')
                  mock(Terminal).puts('removed: otter')
                end

                it 'removes the dude and leaves the dom row as it is' do
                  remove
                end
              end

              context 'when Targets refuses the set' do
                let(:words) { %w[dom gecko rm] }

                before do
                  stub(targets).call { raise Refusal, 'unknown dom: gecko' }
                  dont_allow(writer).drop
                  dont_allow(Dudes::Dom::Retirement).new
                end

                it 'marks nothing and goes up' do
                  expect { sut.remove }.to raise_error(SystemExit)
                end
              end
            end
          end
        end
      end
    end
  end
end
