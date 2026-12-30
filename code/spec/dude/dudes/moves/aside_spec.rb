require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/moves/aside'

module Dude
  module Dudes
    module Moves
      describe Aside do
        let(:registry) { Object.new }
        let(:kit) { Object.new }
        let(:live) { [{ 'name' => 'dude', 'sessionId' => 'x9' }] }
        let(:rows) { { 'dude' => { 'id' => 'd1', 'home' => '/fig/dude' } } }

        before do
          stub(registry).removed { ['dude'] }
          stub(registry).removed_rows { rows }
          stub(kit).live { live }
          stub(kit).taken? { |name, jobs| jobs.any? { _1['name'] == name } }
          stub(Files).exist? { false }
        end

        def goes_aside(home, shared: false, title: home)
          stub(MvNames).removed_home('dude1') { home }
          mock(kit).move('dude', 'dude1') { shared }.ordered
          mock(kit).retitle(title, 'dude', 'dude1').ordered
          mock(kit).mark_was('dude1', 'dude').ordered
        end

        def no_writes
          dont_allow(kit).retitle
          dont_allow(kit).mark_was
        end

        describe '#call' do
          let(:call) { described_class.new('dude', registry, kit).call }

          context 'when the home is his own' do
            before { goes_aside('/fig/dude1') }

            it('moves, retitles and marks him') { expect(call).to eq('dude1') }

            context 'when the removed home is asked for' do
              before do
                mock(MvNames).removed_home('dude1') { '/fig/dude1' }
              end

              it('gives the removed home') { call }
            end
          end

          context 'when another dude shares the home' do
            before { goes_aside('/fig/dude1', shared: true, title: nil) }

            it('keeps the first lines') { expect(call).to eq('dude1') }
          end

          context 'when the row has no home' do
            before { goes_aside(nil) }

            it('gives no home to retitle') { expect(call).to eq('dude1') }
          end

          context 'when the move is refused' do
            before do
              mock(kit).move('dude', 'dude1') { raise SystemExit }
              no_writes
            end

            it('writes nothing') { expect { call }.to raise_error(SystemExit) }
          end

          context 'when given no kit' do
            let(:call) { described_class.new('dude', registry).call }

            before do
              stub(Aside::Kit).new(registry) { kit }
              goes_aside('/fig/dude1')
            end

            it('moves him with its own kit') { expect(call).to eq('dude1') }
          end
        end

        describe '.takeover' do
          let(:takeover) { described_class.takeover(registry, %w[dude], kit) }

          context 'when a live session holds the name' do
            before { goes_aside('/fig/dude1') }

            it('moves him') { expect(takeover).to eq([%w[dude dude1]]) }
          end

          context 'when only his own session has the name' do
            before do
              live.first['sessionId'] = 'd1'
              dont_allow(kit).move
              no_writes
            end

            it('moves nobody') { expect(takeover).to eq([]) }
          end

          context 'when the words do not name him' do
            let(:takeover) { described_class.takeover(registry, %w[fig], kit) }

            before do
              dont_allow(kit).move
              no_writes
            end

            it('leaves him alone') { expect(takeover).to eq([]) }
          end

          context 'when two held dudes are named' do
            let(:rows) do
              {
                'dude' => { 'id' => 'd1', 'home' => '/fig/dude' },
                'dude1' => { 'id' => 'd2' }
              }
            end
            let(:takeover) do
              described_class.takeover(registry, %w[dude dude1], kit)
            end

            before do
              live << { 'name' => 'dude1', 'sessionId' => 'x8' }
              mock(kit).move('dude', 'dude2') { true }.ordered
              mock(kit).retitle(nil, 'dude', 'dude2').ordered
              mock(kit).mark_was('dude2', 'dude').ordered
              mock(kit).move('dude1', 'dude3') { true }.ordered
              mock(kit).retitle(nil, 'dude1', 'dude3').ordered
              mock(kit).mark_was('dude3', 'dude1').ordered
            end

            it('moves each to its own number') do
              expect(takeover).to eq([%w[dude dude2], %w[dude1 dude3]])
            end
          end

          context 'when given no kit' do
            let(:takeover) { described_class.takeover(registry, %w[dude]) }

            before do
              stub(Aside::Kit).new(registry, settings: nil) { kit }
              goes_aside('/fig/dude1')
            end

            it('moves him with its own kit') do
              expect(takeover).to eq([%w[dude dude1]])
            end
          end
        end

        describe '.plan' do
          let(:plan) { described_class.plan(registry, %w[dude], kit) }

          before do
            dont_allow(kit).move
            no_writes
          end

          it('only gives the new name') { expect(plan).to eq([%w[dude dude1]]) }

          context 'when given no kit' do
            let(:plan) { described_class.plan(registry, %w[dude]) }

            before { stub(Aside::Kit).new(registry) { kit } }

            it('gives the new name with its own kit') do
              expect(plan).to eq([%w[dude dude1]])
            end
          end
        end

        describe '.free_name' do
          let(:free) { described_class.free_name('dude', registry, []) }

          before { stub(Aside::Kit).new(registry) { kit } }

          it('gives the first free number') { expect(free).to eq('dude1') }

          context 'when a live dude has the first number' do
            let(:live) { [{ 'name' => 'dude1', 'sessionId' => 'x8' }] }

            it('gives the next one') { expect(free).to eq('dude2') }
          end
        end

        describe '.taken?' do
          let(:taken) { described_class.taken?('dude', registry, live, folder) }
          let(:folder) { Object.new }
          let(:path) { '/fig/dude' }

          before { stub(folder).path { path } }

          it('is taken by another live session') { expect(taken).to be(true) }

          context 'when his own job works and another folder has the name' do
            let(:path) { '/plum/dude' }

            before do
              live.first['sessionId'] = 'd1'
              mock(Files).exist?('/plum/dude') { true }
            end

            it('is taken') { expect(taken).to be(true) }
          end
        end

        describe '.hidden?' do
          let(:hidden) { described_class.hidden?(registry, live, live.first) }
          let(:own) { { 'name' => 'dude', 'sessionId' => 'd1' } }

          it('shows another live session') { expect(hidden).to be(false) }

          it('hides the removed session') do
            expect(described_class.hidden?(registry, live, own)).to be(true)
          end
        end

        describe '.names' do
          let(:rows) { { 'dude' => { 'was' => 'walter' }, 'fig' => {} } }
          let(:names) { described_class.names(registry) }

          it('gives the old names too') { expect(names).to eq(%w[dude walter]) }
        end
      end
    end
  end
end
