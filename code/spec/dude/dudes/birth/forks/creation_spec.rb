require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/birth/forks/creation'
require_relative '../../../../../lib/dude/dudes/roster/listener'

module Dude
  module Dudes
    module Birth
      module Forks
        describe Creation do
          let(:sut) do
            described_class.new('otter ⑂ kit', row, local, session, look)
          end
          let(:row) { Object.new }
          let(:local) { Object.new }
          let(:session) { Object.new }
          let(:look) { Object.new }
          let(:undo) { Object.new }
          let(:maker) { Object.new }
          Listener = Roster::Listener

          before do
            stub(Hush).run { |&work| work.call }
            stub(Undo).new(row, local, session) { undo }
          end

          def status
            sut.call
          rescue SystemExit
            nil
          end

          context 'when the steps are done' do
            before do
              stub(undo).call do |&work|
                work.call
                nil
              end
              mock(Hush).run { |&work| work.call }
              mock(row).hold.ordered
              mock(local).make.ordered
              mock(session).start { 'k9' }.ordered
              mock(row).seat('k9').ordered
              mock(session).wait('k9').ordered
              mock(look).call('k9').ordered
              mock(Terminal).puts('made: otter ⑂ kit').ordered
              dont_allow(Terminal).warn
            end

            it('runs the steps in their order') { sut.call }

            it('runs the steps in a hush') { sut.call }

            it('returns true') { expect(sut.call).to be true }

            it('prints nothing to stderr') { sut.call }
          end

          context 'when a step fails' do
            let(:error) { RuntimeError.new('no paint') }

            before { stub(undo).call { error } }

            describe 'the failed line' do
              before { mock(Terminal).warn('otter ⑂ kit: no paint') }

              it('prints the failed line') { sut.call }
            end

            context 'with a quiet screen' do
              before { stub(Warning).warn }

              it 'returns false' do
                expect(sut.call).to be false
              end
            end

            context 'when it was stopped by a signal' do
              let(:error) { SignalException.new('TERM') }

              before do
                mock(Terminal).warn('interrupted')
                mock(Terminal).exit(1) { raise SystemExit }
              end

              it('prints the interrupted line and exits 1') { status }
            end
          end

          context 'when claude is missing' do
            let(:error) do
              raise Claude::Failure::Missing, 'claude is not on PATH'
            rescue Claude::Failure::Missing => e
              e
            end

            before { stub(undo).call { error } }

            it 'raises it again' do
              expect { sut.call }.to raise_error(Claude::Failure::Missing)
            end
          end

          describe '.of' do
            let(:dude) { Object.new }
            let(:registry) { Object.new }
            let(:name) { 'otter ⑂ kit' }

            before do
              stub(dude).name { 'otter' }
              stub(Row).new(name, dude, 'kit') { row }
              stub(Listener).for(:fork) { maker }
              stub(maker).new(name) { local }
              stub(Session).new(name, dude, registry) { session }
              stub(Look).new(dude) { look }
              stub(undo).call do |&work|
                work.call
                nil
              end
              mock(row).hold.ordered
              mock(local).make.ordered
              mock(session).start { 'k9' }.ordered
              mock(row).seat('k9').ordered
              mock(session).wait('k9').ordered
              mock(look).call('k9').ordered
              mock(Terminal).puts('made: otter ⑂ kit').ordered
            end

            it 'makes the fork from its parts and the look' do
              described_class.of(dude, 'kit', registry).call
            end
          end
        end
      end
    end
  end
end
