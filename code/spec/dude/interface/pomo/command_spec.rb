require_relative '../../../spec_helper'
require 'dude/interface/pomo/command'

module Dude
  module Interface
    module Pomo
      describe Command do
        let(:timer) { Object.new }
        let(:alert) { Object.new }
        let(:phase) { Object.new }
        let(:sut) { described_class.new }

        before do
          stub(Phase).named(anything) { phase }
          stub(Alert).new(anything) { alert }
          stub(Timer).new(alert: alert) { timer }
          stub(timer).on { nil }
        end

        context 'with no words' do
          before { mock(timer).on(phase, []) }

          it('starts the timer on the phase of the order') { sut.run([]) }
        end

        context 'with a phase and a flag' do
          before { mock(timer).on(phase, %w[-sound]) }

          it('starts the timer with the flags') { sut.run(%w[-sound break]) }
        end

        context 'with a flag' do
          before { mock(Alert).new(%w[-sound]) { alert } }

          it('gives the flags to the alert') { sut.run(%w[-sound]) }
        end

        context 'with an unknown word' do
          let(:error) { /pomo does not know gecko/ }

          before do
            dont_allow(timer).on(anything, anything)
            mock(Terminal).abort(error) { raise SystemExit }
          end

          def run
            sut.run(%w[gecko])
          end

          it('aborts with the error of the order') do
            expect { run }.to raise_error(SystemExit)
          end

          it('starts nothing') { expect { run }.to raise_error(SystemExit) }
        end
      end
    end
  end
end
