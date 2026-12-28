require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/status_line/section_builder'

module Dude
  module StatusLine
    describe SectionBuilder, 'bands' do
      before { stub(Env).[]('TERMINAL_EMULATOR') { nil } }

      let(:sut) do
        described_class.new(
          session, nil, 0, {}, account: account, sun: sun, week: week
        )
      end
      let(:usage) { sut.build(%w[usage]).compact }
      let(:session) { { 'rate_limits' => limits } }
      let(:limits) { { 'five_hour' => use, 'seven_day' => use } }
      let(:use) { { 'used_percentage' => 41 } }
      let(:account) { Object.new }
      let(:sun) { Object.new }
      let(:week) { Object.new }
      let(:hours) { Object.new }
      let(:days) { Object.new }
      let(:colors) { [nil, nil] }

      let(:cells) { '████░░░░░' }

      def plain(emoji)
        "#{Format::COLORS[:green]}#{emoji} #{cells}#{Format::COLORS[:reset]}"
      end

      def bars = "#{Format::COLORS[:green]}#{cells}#{Format::COLORS[:reset]}"

      def banded(bg, emoji)
        "#{Format::COLORS[bg]}#{emoji} #{Format::COLORS[:reset]}#{bars}"
      end

      before do
        stub(account).subscription? { true }
        stub(account).enterprise? { false }
        stub(sun).new(session) { hours }
        stub(week).new(session) { days }
        stub(hours).call { colors[0] }
        stub(days).call { colors[1] }
        stub(hours).list_data { nil }
      end

      it('has a plain sun') { expect(usage[0]).to eq(plain('🌞')) }
      it('has a plain moon') { expect(usage[1]).to eq(plain('🌛')) }

      context 'when the hours are yellow' do
        let(:colors) { [:yellow, nil] }

        it('paints the sun') { expect(usage[0]).to eq(banded(:bg_yellow, '🌞')) }
        it('leaves the moon') { expect(usage[1]).to eq(plain('🌛')) }
      end

      context 'when the days are yellow' do
        let(:colors) { [nil, :yellow] }

        it('leaves the sun') { expect(usage[0]).to eq(plain('🌞')) }
        it('paints the moon') do
          expect(usage[1]).to eq(banded(:bg_yellow, '🌛'))
        end
      end

      context 'when both are red' do
        let(:colors) { %i[red red] }

        it('paints the sun') { expect(usage[0]).to eq(banded(:bg_red, '🌞')) }
        it('paints the moon') { expect(usage[1]).to eq(banded(:bg_red, '🌛')) }
      end

      context 'without a five hour window' do
        let(:limits) { { 'seven_day' => use } }

        let(:empty_sun) do
          "#{Format::COLORS[:green]}🌞 #{'░' * 9}#{Format::COLORS[:reset]}"
        end

        before { dont_allow(sun).new(session) }

        it('makes no sun band') { expect(usage[0]).to eq(empty_sun) }
      end

      context 'without parts' do
        let(:sut) { described_class.new(session, nil, 0, {}) }
        let(:colors) { %i[red yellow] }
        let(:want) { banded(:bg_red, '🌞') + banded(:bg_yellow, '🌛') }

        before do
          stub(Bands).sun_band { sun }
          stub(Bands).week_band { week }
          mock(Account).new(session) { account }
          mock(sun).new(session) { hours }
          mock(week).new(session) { days }
        end

        it('asks the real bands') { expect(usage.join).to eq(want) }
      end
    end
  end
end
