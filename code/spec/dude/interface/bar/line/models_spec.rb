require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/interface/bar/line/models'

module Dude
  module Interface
    describe Bar::Line::Models do
      before { stub(Env).[]('TERMINAL_EMULATOR') { nil } }

      let(:sut) { described_class.new(session, counts, account) }
      let(:session) { { 'model' => { 'id' => model } } }
      let(:model) { 'claude-opus-4-8' }
      let(:account) { Object.new }
      let(:subscribed) { true }

      before { stub(account).subscription? { subscribed } }

      def green(text) = "\e[32m#{text}\e[0m"

      def current(text) = "\e[42m\e[97m#{text}\e[0m"

      describe '#to_s' do
        context 'with many models' do
          let(:counts) { { 'haiku' => 47, 'opus' => 12, 'sonnet' => 41 } }
          let(:bar) { "#{green('🐸⁵')}#{green('🎸⁴')}#{current('🎭¹')}" }

          it(
            'shows the share of each, most used first, the current one marked'
          ) do
            expect(sut.to_s).to eq(bar)
          end

          context 'without a subscription' do
            let(:subscribed) { false }

            it('shows only the current model') { expect(sut.to_s).to eq('🎭') }

            it('has no plan') { expect(sut).to be_no_plan }
          end
        end

        context 'with no counts' do
          let(:counts) { {} }

          it('shows only the current model') { expect(sut.personal).to eq('🎭') }
        end

        context 'with only another model' do
          let(:counts) { { 'haiku' => 100 } }

          it('shows it in full') { expect(sut.to_s).to eq(green('🐸¹⁰')) }
        end

        context 'with an unknown model id' do
          let(:model) { 'claude-mystery-1' }
          let(:counts) { { 'haiku' => 100 } }

          it('shows it unmarked') { expect(sut.to_s).to eq(green('🐸¹⁰')) }
        end

        context 'with only the current model' do
          let(:counts) { { 'opus' => 42 } }

          it('shows it in full, marked') do
            expect(sut.to_s).to eq(current('🎭¹⁰'))
          end
        end

        context 'when the current model has no requests' do
          let(:model) { 'claude-opus-5' }
          let(:counts) { { 'haiku' => 100, 'opus' => 0 } }

          it('leaves it out') { expect(sut.to_s).to eq(green('🐸¹⁰')) }
        end

        context 'with two models at zero' do
          let(:counts) do
            { 'sonnet' => 0, 'haiku' => 50, 'fable' => 0, 'opus' => 50 }
          end
          let(:bar) { "#{green('🐸⁵')}#{current('🎭⁵')}" }

          it('leaves both out') { expect(sut.to_s).to eq(bar) }
        end

        context 'with two equal models' do
          let(:counts) { { 'haiku' => 100, 'opus' => 100 } }
          let(:bar) { "#{green('🐸⁵')}#{current('🎭⁵')}" }

          it('shows a half of each') { expect(sut.to_s).to eq(bar) }
        end

        context 'with 49% and 51%' do
          let(:counts) { { 'haiku' => 49, 'opus' => 51 } }
          let(:bar) { "#{current('🎭⁵')}#{green('🐸⁵')}" }

          it('rounds both to 5') { expect(sut.to_s).to eq(bar) }
        end

        context 'with 50 of haiku and 10 of opus' do
          let(:counts) { { 'haiku' => 50, 'sonnet' => 0, 'opus' => 10 } }
          let(:bar) { "#{green('🐸⁸')}#{current('🎭²')}" }

          it('shows 8 and 2') { expect(sut.to_s).to eq(bar) }
        end

        context 'with three equal models' do
          let(:model) { 'claude-sonnet-4-5' }
          let(:counts) { { 'haiku' => 10, 'sonnet' => 10, 'opus' => 10 } }
          let(:bar) { "#{green('🐸⁴')}#{current('🎸³')}#{green('🎭³')}" }

          it('shows 4, 3 and 3') { expect(sut.to_s).to eq(bar) }
        end

        context 'with four equal models' do
          let(:counts) { %w[haiku opus sonnet fable].to_h { [_1, 1] } }
          let(:shown) { sut.to_s.scan(/[🐸🎭🎸🦄]/) }
          let(:cells) { sut.to_s.scan(/[⁰¹²³⁴⁵]/) }
          let(:emojis) { %w[🐸 🎭 🎸 🦄] }
          let(:split) { %w[³ ³ ² ²] }

          it('shows each') { expect(shown).to contain_exactly(*emojis) }

          it('splits ten cells') { expect(cells).to contain_exactly(*split) }
        end

        context 'with a model of a tenth share' do
          let(:counts) { { 'haiku' => 1, 'opus' => 99 } }
          let(:bar) { "#{current('🎭⁹')}#{green('🐸¹')}" }

          it('gives it one cell') { expect(sut.to_s).to eq(bar) }
        end

        context 'with models of 98, 2 and 1 counts' do
          let(:counts) { { 'opus' => 98, 'sonnet' => 2, 'haiku' => 1 } }
          let(:bar) { "#{current('🎭⁸')}#{green('🎸¹')}#{green('🐸¹')}" }

          it('trims only the cells above one') { expect(sut.to_s).to eq(bar) }
        end

        context 'with three models of 36, 35 and 29 counts' do
          let(:counts) { { 'haiku' => 36, 'opus' => 35, 'sonnet' => 29 } }
          let(:bar) { "#{green('🐸³')}#{current('🎭⁴')}#{green('🎸³')}" }

          it('trims the first model one cell') { expect(sut.to_s).to eq(bar) }
        end

        context 'with four models of 36, 35, 28 and 1 counts' do
          let(:counts) do
            { 'haiku' => 36, 'opus' => 35, 'sonnet' => 28, 'fable' => 1 }
          end
          let(:bar) do
            "#{green('🐸³')}#{current('🎭³')}#{green('🎸³')}#{green('🦄¹')}"
          end

          it('trims the first two models') { expect(sut.to_s).to eq(bar) }
        end

        context 'with four models of 80, 15, 3 and 2 counts' do
          let(:counts) do
            { 'haiku' => 80, 'opus' => 15, 'sonnet' => 3, 'fable' => 2 }
          end
          let(:bar) do
            "#{green('🐸⁷')}#{current('🎭¹')}#{green('🎸¹')}#{green('🦄¹')}"
          end

          it('trims the two to one, not the top') do
            expect(sut.to_s).to eq(bar)
          end
        end

        context 'with no model id' do
          let(:session) { {} }
          let(:counts) { {} }

          it('shows nothing') { expect(sut.personal).to eq('') }
        end

        context 'with no counts and no account given' do
          let(:sut) { described_class.new(session, {}) }

          before { mock(Claude::Account).new(session) { account } }

          it('shows the current model') { expect(sut.personal).to eq('🎭') }
        end
      end
    end
  end
end
