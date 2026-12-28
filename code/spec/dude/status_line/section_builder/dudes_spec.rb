require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/status_line/section_builder'

module Dude
  module StatusLine
    describe SectionBuilder, 'dudes' do
      before { stub(env).[]('TERMINAL_EMULATOR') { nil } }

      let(:sut) do
        described_class.new(
          session, nil, 0, {}, account: account, sun: sun, week: week,
          list: list
        )
      end
      let(:usage) { sut.build(%w[usage]).compact }
      let(:session) { { 'rate_limits' => { 'five_hour' => {} } } }
      let(:account) { Object.new }
      let(:sun) { Object.new }
      let(:week) { Object.new }
      let(:list) { Object.new }
      let(:band) { Object.new }
      let(:dudes) { Object.new }
      let(:data) { %w[usage registry] }
      let(:paint) { ink_colors }
      let(:hot) { '🧙' }

      def quiet(emoji)
        "#{paint[:green]}#{emoji} #{'░' * 9}#{paint[:reset]}"
      end

      before do
        stub(account).subscription? { true }
        stub(account).enterprise? { false }
        mock(band).call { nil }
      end

      context 'with the five hours' do
        before do
          dont_allow(week).new(session)
          mock(sun).new(session) { band }
          mock(band).list_data { data }
        end

        context 'when a dude is hot' do
          let(:want) { [quiet('🌞'), hot, quiet('🌛')] }

          before do
            mock(list).new('usage', 'registry') { dudes }
            mock(dudes).call { hot }
          end

          it('is after the sun') { expect(usage).to eq(want) }
        end

        context 'when no dude is hot' do
          before do
            mock(list).new('usage', 'registry') { dudes }
            mock(dudes).call { '' }
          end

          it('has no dude piece') do
            expect(usage).to eq([quiet('🌞'), quiet('🌛')])
          end
        end

        context 'when the cache is stale' do
          let(:data) { nil }

          before { dont_allow(list).new }

          it('has no dude piece') do
            expect(usage).to eq([quiet('🌞'), quiet('🌛')])
          end
        end
      end

      context 'with only the seven days' do
        let(:session) { { 'rate_limits' => { 'seven_day' => {} } } }

        before { mock(week).new(session) { band } }

        it('has no dude piece') do
          expect(usage).to eq([quiet('🌞'), quiet('🌛')])
        end
      end
    end
  end
end
