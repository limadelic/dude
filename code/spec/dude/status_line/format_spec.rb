require_relative '../../spec_helper'
require_relative '../../../lib/dude/status_line/format'

module Dude
  module StatusLine
    module Format
      describe Format do
        include Format

        let(:fmt) { described_class }
        let(:colors) { COLORS }
        let(:green) { colors[:green] }
        let(:yellow) { colors[:yellow] }
        let(:red) { colors[:red] }
        let(:reset) { colors[:reset] }
        let(:white) { WHITE }
        let(:bg_green) { colors[:bg_green] }
        let(:bg_yellow) { colors[:bg_yellow] }
        let(:bg_red) { colors[:bg_red] }
        let(:bars) { '█████░░░░' }

        describe 'codes' do
          let(:pins) do
            {
              "\e[31m" => :red,
              "\e[32m" => :green,
              "\e[38;5;226m" => :yellow,
              "\e[0m" => :reset,
              "\e[42m" => :bg_green,
              "\e[41m" => :bg_red,
              "\e[48;5;226m" => :bg_yellow,
              "\e[97m" => :white
            }
          end

          COLORS.each_key do |key|
            it("sets #{key} to its code") do
              expect(pins[colors[key]]).to eq(key)
            end
          end

          it('sets white to its code') { expect(pins[white]).to eq(:white) }
        end

        describe '#clamp' do
          {
            'returns 0 for negative values' => [-10, 0],
            'returns 100 for values above 100' => [150, 100],
            'returns value when between 0 and 100' => [50, 50],
            'returns 0 for exactly 0' => [0, 0],
            'returns 100 for exactly 100' => [100, 100]
          }.each do |name, (value, wanted)|
            it(name) { expect(clamp(value)).to eq(wanted) }
          end
        end

        describe '#pct_color' do
          {
            'returns green below threshold' => [25, :green],
            'returns green at lower threshold minus 1' => [32, :green],
            'returns yellow at lower threshold' => [33, :yellow],
            'returns yellow above lower threshold' => [50, :yellow],
            'returns yellow at upper threshold' => [66, :yellow],
            'returns red just above upper threshold' => [67, :red],
            'returns red above upper threshold' => [75, :red],
            'returns red at high value' => [100, :red],
            'returns green for 0' => [0, :green]
          }.each do |name, (pct, color)|
            it(name) { expect(pct_color(pct)).to eq(colors[color]) }
          end
        end

        describe '#bar' do
          let(:terminal) { nil }
          before { stub(env).[]('TERMINAL_EMULATOR') { terminal } }

          let(:plain) { fmt.strip(bar(50, '🧠')) }
          let(:low) { bar(10, '🎯') }
          let(:custom) { bar(25, '💰', color: red) }
          let(:explicit) { bar(40, '🎯', lo: 50, hi: 75, color: red) }
          let(:lo_custom) { bar(40, '🎯', lo: 50, hi: 75) }
          let(:zero) { fmt.strip(bar(0, '🧠')) }
          let(:small) { fmt.strip(bar(1, '🧠')) }
          let(:full) { fmt.strip(bar(150, '🎯')) }
          let(:empty) { fmt.strip(bar(-10, '🎯')) }
          let(:sun) { fmt.strip(bar(50, '🌞')) }

          {
            'includes emoji in output' => '🧠',
            'includes filled blocks' => '█',
            'includes empty blocks' => '░'
          }.each do |name, char|
            it(name) { expect(plain).to include(char) }
          end

          it('applies green color for low values') do
            expect(low).to include(green)
          end
          it('applies custom color when provided') do
            expect(custom).to include(red)
          end
          it('explicit color overrides') { expect(explicit).to include(red) }
          it('respects custom lo threshold') do
            expect(lo_custom).to include(green)
          end

          {
            'uses yellow from 33 up' => [33, :yellow, '███░░░░░░'],
            'uses red above 66' => [67, :red, '██████░░░'],
            'clamps 66.5 to 66 before the color' => [66.5, :yellow, '██████░░░']
          }.each do |name, (pct, color, filled)|
            it(name) { expect(bar(pct, '🎯')).to eq(painted(color, filled)) }
          end

          def painted(color, filled)
            "#{colors[color]}🎯 #{filled}#{reset}"
          end

          it('spaces emoji from bars') { expect(plain).to eq("🧠 #{bars}") }
          it('shows 0 blocks at 0%') { expect(zero.count('█')).to eq(0) }
          it('shows at least 1 block') { expect(small.count('█')).to be >= 1 }
          it('caps the bar at 100 percent') do
            expect(full).to eq('🎯 █████████')
          end
          it('empties the bar below 0 percent') do
            expect(empty).to eq('🎯 ░░░░░░░░░')
          end

          describe 'terminal default' do
            context 'in JetBrains' do
              let(:terminal) { 'JetBrains-JediTerm' }

              it('adds a second space') { expect(sun).to eq('🌞  █████░░░░') }
            end

            context 'outside JetBrains' do
              let(:terminal) { nil }

              it('keeps one space before bars') do
                expect(sun).to eq('🌞 █████░░░░')
              end
            end
          end

          describe 'emoji spacing' do
            let(:band) { nil }

            subject { bar(50, emoji, band: band) }

            context 'with brain emoji' do
              let(:emoji) { '🧠' }
              let(:want) { "#{yellow}🧠 #{bars}#{reset}" }

              it('keeps one space before bars') { expect(subject).to eq(want) }

              context 'with red band' do
                let(:band) { :red }
                let(:want) { "#{bg_red}🧠 #{reset}#{yellow}#{bars}#{reset}" }

                it('keeps one space with a red band') do
                  expect(subject).to eq(want)
                end
              end
            end

            context 'with moon emoji' do
              let(:emoji) { '🌛' }
              let(:want) { "#{yellow}🌛 #{bars}#{reset}" }

              it('keeps one space before bars') { expect(subject).to eq(want) }
            end

            context 'with sun emoji' do
              let(:emoji) { '🌞' }
              let(:want) { "#{yellow}🌞 #{bars}#{reset}" }

              it('keeps one space before bars') { expect(subject).to eq(want) }

              context 'with band' do
                let(:band) { :yellow }
                let(:want) { "#{bg_yellow}🌞 #{reset}#{yellow}#{bars}#{reset}" }

                it('keeps one space with a band') do
                  expect(subject).to eq(want)
                end
              end

              context 'with JetBrains' do
                let(:terminal) { 'JetBrains-JediTerm' }
                let(:want) { "#{yellow}🌞  #{bars}#{reset}" }

                it('adds a second space before bars') do
                  expect(subject).to eq(want)
                end

                context 'with band' do
                  let(:band) { :yellow }
                  let(:want) do
                    "#{bg_yellow}🌞 #{reset}#{yellow} #{bars}#{reset}"
                  end

                  it('adds a space with a band') { expect(subject).to eq(want) }
                end
              end
            end
          end
        end

        describe '#emoji_str' do
          let(:output) { emoji_str('🎭', green, '³') }
          let(:plain) { fmt.strip(output) }

          it('includes emoji in output') { expect(plain).to include('🎭') }
          it('includes superscript in output') { expect(plain).to include('³') }
          it('includes color code') { expect(output).to include(green) }

          context 'in JetBrains' do
            before do
              stub(env).[]('TERMINAL_EMULATOR') { 'JetBrains-JediTerm' }
            end

            it('adds a space') { expect(fmt.strip(output)).to eq('🎭 ³') }
          end

          context 'outside JetBrains' do
            before { stub(env).[]('TERMINAL_EMULATOR') { nil } }

            it('no space') { expect(fmt.strip(output)).to eq('🎭³') }
            it('colors the emoji') do
              expect(output).to eq("#{green}🎭³#{reset}")
            end
          end
        end

        describe '#emoji_group' do
          describe 'inactive emoji' do
            let(:output) { emoji_group('🎭', 5, false, green) }

            it('includes color code') { expect(output).to include(green) }

            context 'in JetBrains' do
              before do
                stub(env).[]('TERMINAL_EMULATOR') { 'JetBrains-JediTerm' }
              end

              it('adds a space') { expect(fmt.strip(output)).to eq('🎭 ⁵') }
            end

            context 'outside JetBrains' do
              before { stub(env).[]('TERMINAL_EMULATOR') { nil } }

              it('no space') { expect(fmt.strip(output)).to eq('🎭⁵') }
            end
          end

          describe 'active emoji' do
            let(:output) { emoji_group('🎭', 5, true, green) }
            let(:on_yellow) { emoji_group('🎭', 5, true, yellow) }
            let(:on_red) { emoji_group('🎭', 5, true, red) }

            let(:black) { "\e[30m" }
            let(:want_yellow) { "#{bg_yellow}#{black}🎭⁵#{reset}" }
            let(:want_red) { "#{bg_red}#{white}🎭⁵#{reset}" }

            before { stub(env).[]('TERMINAL_EMULATOR') { nil } }

            it('includes background color') do
              expect(output).to include(bg_green)
            end
            it('uses black text on yellow') do
              expect(on_yellow).to include(black)
            end
            it('uses yellow background') do
              expect(on_yellow).to eq(want_yellow)
            end
            it('uses red background') { expect(on_red).to eq(want_red) }
            it('white text on green') { expect(output).to include(white) }
            it('white text on red') { expect(on_red).to include(white) }

            context 'in JetBrains' do
              before do
                stub(env).[]('TERMINAL_EMULATOR') { 'JetBrains-JediTerm' }
              end

              it('adds a space') { expect(fmt.strip(output)).to eq('🎭 ⁵') }
            end

            context 'outside JetBrains' do
              before { stub(env).[]('TERMINAL_EMULATOR') { nil } }

              it('no space') { expect(fmt.strip(output)).to eq('🎭⁵') }
            end
          end

          describe 'superscript of the count' do
            def count_text(count)
              fmt.strip(emoji_group('🎭', count, false, green))
            end

            {
              'renders multi-digit count 10' => [10, '¹⁰'],
              'renders multi-digit count 42' => [42, '⁴²'],
              'renders multi-digit count 137' => [137, '¹³⁷'],
              'renders multi-digit count 689' => [689, '⁶⁸⁹'],
              'uses exact superscript for count 0' => [0, '⁰']
            }.each do |name, (count, wanted)|
              it(name) { expect(count_text(count)).to include(wanted) }
            end
          end
        end

        describe '.strip' do
          codes = COLORS

          {
            'removes ANSI codes' =>
              ["#{codes[:green]}test#{codes[:reset]}", 'test'],
            'preserves non-ANSI text' => ['plain text', 'plain text'],
            'removes multiple ANSI codes' => [
              "#{codes[:green]}🎭#{codes[:bg_green]}⁵#{codes[:reset]}", '🎭⁵'
            ]
          }.each do |name, (input, wanted)|
            it(name) { expect(fmt.strip(input)).to eq(wanted) }
          end

          it('removes a bare reset') { expect(fmt.strip("\e[m")).to eq('') }
        end
      end
    end
  end
end
