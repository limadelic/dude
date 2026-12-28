require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/status_line/section_builder'

module Dude
  module StatusLine
    class SectionBuilder
      describe SectionBuilder, 'limits' do
        before { stub(env).[]('TERMINAL_EMULATOR') { nil } }

        let(:sut) do
          described_class.new(
            session, nil, 0, {}, account: account, sun: sun, week: week,
            spend: spend
          )
        end
        let(:usage) { sut.build(%w[usage]).compact }
        let(:session) { { 'rate_limits' => limits } }
        let(:limits) { { 'five_hour' => hours, 'seven_day' => days } }
        let(:hours) { { 'used_percentage' => 41, 'resets_at' => now + 3600 } }
        let(:days) do
          { 'used_percentage' => 4, 'resets_at' => now + 86400 * 3 }
        end
        let(:now) { Time.now.to_i }
        let(:account) { Object.new }
        let(:sun) { Object.new }
        let(:week) { Object.new }
        let(:spend) { Object.new }
        let(:token) { Object.new }
        let(:band) { Object.new }
        let(:enterprise) { false }
        let(:office) { ENTERPRISE_MARK }
        let(:paint) { ink_colors }

        def bar(color, emoji, filled)
          "#{paint[color]}#{emoji} #{'█' * filled}#{'░' * (9 - filled)}" \
    "#{paint[:reset]}"
        end

        before do
          stub(account).subscription? { true }
          stub(account).enterprise? { enterprise }
          stub(sun).new(session) { band }
          stub(week).new(session) { band }
          stub(band).call { nil }
          stub(band).list_data { nil }
          dont_allow(spend).new
        end

        it('has a green sun') { expect(usage[0]).to eq(bar(:green, '🌞', 4)) }
        it('then a green moon') { expect(usage[1]).to eq(bar(:green, '🌛', 1)) }

        context 'on enterprise with a window' do
          let(:enterprise) { true }

          it('has the mark before the bars') { expect(usage[0]).to eq(office) }
        end

        context 'when the use runs ahead of the clock' do
          before { [hours, days].each { |use| use['used_percentage'] = 99 } }

          it('has a yellow sun') do
            expect(usage[0]).to eq(bar(:yellow, '🌞', 9))
          end
          it('has a yellow moon') do
            expect(usage[1]).to eq(bar(:yellow, '🌛', 9))
          end
        end

        context 'when the use is level with the clock' do
          let(:hours) { { 'used_percentage' => 80, 'resets_at' => now + 3510 } }

          it('is green at the edge') do
            expect(usage[0]).to eq(bar(:green, '🌞', 7))
          end
        end

        context 'when the use is just past the clock' do
          let(:hours) { { 'used_percentage' => 81, 'resets_at' => now + 3510 } }

          it('is yellow past it') do
            expect(usage[0]).to eq(bar(:yellow, '🌞', 7))
          end
        end

        context 'with only the five hours' do
          before { limits.delete('seven_day') }

          it('has an empty moon') do
            expect(usage[1]).to eq(bar(:green, '🌛', 0))
          end
        end

        context 'with only the seven days' do
          before { limits.delete('five_hour') }

          it('has an empty sun first') do
            expect(usage[0]).to eq(bar(:green, '🌞', 0))
          end
          it('has the moon after it') do
            expect(usage[1]).to eq(bar(:green, '🌛', 1))
          end
        end

        context 'when the week is young and the moon is used' do
          let(:days) do
            { 'used_percentage' => 55, 'resets_at' => now + 259_200 }
          end

          it('is green on the moon') do
            expect(usage[1]).to eq(bar(:green, '🌛', 5))
          end
        end

        context 'before the first API answer' do
          let(:session) { {} }

          before do
            stub(Spend).token { token }
            dont_allow(token).fetch
          end

          it('has an empty sun') { expect(usage[0]).to eq(bar(:green, '🌞', 0)) }
          it('has an empty moon') do
            expect(usage[1]).to eq(bar(:green, '🌛', 0))
          end
        end
      end
    end
  end
end
