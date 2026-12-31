require_relative '../../../spec_helper'
require 'dude/interface/bar'

module Dude
  module Interface
    describe Bar::Pieces do
      let(:state) { Object.new }
      let(:switch) { Object.new }
      let(:valid) { true }
      let(:word) { 'on' }
      let(:sut) { described_class.new(state, switch) }

      def tell(...)
        sut.public_send(...)
      rescue SystemExit => e
        raise "stopped: #{e.message}"
      end

      def set_on = sut.set('models', 'on')

      before do
        stub(state).names { %w[context models] }
        stub(state).valid? { valid }
        stub(switch).word { word }
        stub(switch).on? { true }
        dont_allow(switch).off
        dont_allow(Claude::Settings::SettingsFile).new
      end

      describe '#set' do
        context 'with on and the bar off' do
          before do
            stub(switch).on? { false }
            mock(switch).on
            mock(state).set('models', true)
            mock(Terminal).puts('models is on')
          end

          it('turns the bar on first') { tell(:set, 'models', 'on') }
        end

        context 'with on, the bar off and another status line' do
          before do
            stub(switch).on? { false }
            mock(switch).on { raise SystemExit }
            dont_allow(state).set
          end

          it('writes no state') { expect { set_on }.to raise_error(SystemExit) }
        end

        context 'with off' do
          before do
            mock(state).set('context', false)
            mock(Terminal).puts('brain is off')
          end

          it 'puts the piece off and says so by its own word' do
            tell(:set, 'context', 'off')
          end
        end

        context 'with on' do
          before do
            dont_allow(switch).on
            mock(state).set('models', true)
            mock(Terminal).puts('models is on')
          end

          it 'puts the piece on and says so' do
            tell(:set, 'models', 'on')
          end
        end
      end

      describe '#sort' do
        before do
          mock(state).sort(%w[models context]) do
            stub(state).states { { 'models' => true, 'context' => false } }
          end
          mock(Terminal).puts("bar #{word}").ordered
          mock(Terminal).puts('models on').ordered
          mock(Terminal).puts('brain off').ordered
        end

        it 'sorts, then lists the bar and each piece in order' do
          tell(:sort, %w[models context])
        end

        context 'with the bar off' do
          let(:word) { 'off' }

          it 'lists the bar as off' do
            tell(:sort, %w[models context])
          end
        end
      end

      context 'with nothing to change' do
        let(:nope) do
          'no piece named nope, pick from: brain, pomo, sun, moon, ' \
          'models, account'
        end

        before do
          dont_allow(state).set
          dont_allow(state).sort
        end

        it('sets no unknown piece') do
          expect_abort(nope) { sut.set('nope', 'on') }
        end

        it('sorts no unknown piece') do
          expect_abort(nope) { sut.sort(%w[nope]) }
        end

        context 'when the state is broken' do
          let(:valid) { false }
          let(:msg) { 'bar.json is not valid JSON' }

          it('sets nothing') { expect_abort(msg) { sut.set('models', 'on') } }

          it('sorts no piece') do
            expect_abort('bar.json is not valid JSON') { sut.sort([]) }
          end

          it('names the piece first') do
            expect_abort(nope) { sut.sort(%w[nope]) }
          end
        end
      end
    end
  end
end
