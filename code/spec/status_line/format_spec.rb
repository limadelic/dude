require_relative '../spec_helper'
require_relative '../../lib/dude/status_line/format'

describe Dude::StatusLine::Format do
  include RR::DSL
  include Dude::StatusLine::Format

  let(:fmt) { described_class }
  let(:colors) { described_class::COLORS }
  let(:green) { colors[:green] }
  let(:yellow) { colors[:yellow] }
  let(:red) { colors[:red] }
  let(:reset) { colors[:reset] }
  let(:white) { described_class::WHITE }
  let(:bg_green) { colors[:bg_green] }
  let(:bg_yellow) { colors[:bg_yellow] }
  let(:bg_red) { colors[:bg_red] }
  let(:bars) { '█████░░░░' }

  describe 'codes' do
    {
      green: "\e[32m",
      yellow: "\e[38;5;226m",
      red: "\e[31m",
      reset: "\e[0m",
      bg_green: "\e[42m",
      bg_red: "\e[41m",
      bg_yellow: "\e[48;5;226m"
    }.each do |key, code|
      it("sets #{key} to its code") { expect(colors[key]).to eq(code) }
    end

    it('sets white to its code') { expect(white).to eq("\e[97m") }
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

  describe '#percentage' do
    {
      'calculates simple percentage' => [25, 100, 25],
      'returns 0 when total is zero' => [10, 0, 0],
      'rounds percentage correctly' => [1, 3, 33],
      'truncates 2 of 3 to 66' => [2, 3, 66],
      'calculates percentage for half' => [50, 100, 50]
    }.each do |name, (part, total, wanted)|
      it(name) { expect(percentage(part, total)).to eq(wanted) }
    end
  end

  describe '#bar' do
    let(:terminal) { nil }
    before { stub(ENV).[]('TERMINAL_EMULATOR') { terminal } }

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

    it('applies green color for low values') { expect(low).to include(green) }
    it('applies custom color when provided') { expect(custom).to include(red) }
    it('explicit color overrides') { expect(explicit).to include(red) }
    it('respects custom lo threshold') { expect(lo_custom).to include(green) }

    {
      'uses yellow from 33 up' => [33, :yellow],
      'uses red above 66' => [67, :red],
      'clamps 66.5 to 66 before the color' => [66.5, :yellow]
    }.each do |name, (pct, color)|
      it(name) { expect(bar(pct, '🎯')).to include(colors[color]) }
    end

    it('spaces emoji from bars') { expect(plain).to match(/🧠 +[█░]+/) }
    it('shows 0 blocks at 0%') { expect(zero.count('█')).to eq(0) }
    it('shows at least 1 block') { expect(small.count('█')).to be >= 1 }
    it('caps the bar at 100 percent') { expect(full).to include('█' * 9) }
    it('empties the bar below 0 percent') { expect(empty).to include('░' * 9) }
    it('no band by default') { expect(bar(50, '🧠')).not_to include("\e[41m") }

    describe 'terminal default' do
      context 'in JetBrains' do
        let(:terminal) { 'JetBrains-JediTerm' }

        it('adds a second space') { expect(sun).to eq('🌞  █████░░░░') }
      end

      context 'outside JetBrains' do
        let(:terminal) { nil }

        it('keeps one space before bars') { expect(sun).to eq('🌞 █████░░░░') }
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

          it('keeps one space with a red band') { expect(subject).to eq(want) }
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

          it('keeps one space with a band') { expect(subject).to eq(want) }
        end

        context 'with JetBrains' do
          let(:terminal) { 'JetBrains-JediTerm' }
          let(:want) { "#{yellow}🌞  #{bars}#{reset}" }

          it('adds a second space before bars') { expect(subject).to eq(want) }

          context 'with band' do
            let(:band) { :yellow }
            let(:want) { "#{bg_yellow}🌞 #{reset}#{yellow} #{bars}#{reset}" }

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
    it('includes reset code') { expect(output).to include(reset) }
    it('spaces emoji and superscript') { expect(plain).to match(/🎭 *³/) }

    context 'in JetBrains' do
      before { stub(ENV).[]('TERMINAL_EMULATOR') { 'JetBrains-JediTerm' } }

      it('adds a space') { expect(fmt.strip(output)).to eq('🎭 ³') }
    end

    context 'outside JetBrains' do
      before { stub(ENV).[]('TERMINAL_EMULATOR') { nil } }

      it('no space') { expect(fmt.strip(output)).to eq('🎭³') }
      it('colors the emoji') { expect(output).to eq("#{green}🎭³#{reset}") }
    end
  end

  describe '#emoji_group' do
    describe 'inactive emoji' do
      let(:output) { emoji_group('🎭', 5, false, green) }
      let(:plain) { fmt.strip(output) }

      it('formats the count') { expect(plain).to match(/🎭 *⁵/) }
      it('includes color code') { expect(output).to include(green) }

      context 'in JetBrains' do
        before { stub(ENV).[]('TERMINAL_EMULATOR') { 'JetBrains-JediTerm' } }

        it('adds a space') { expect(fmt.strip(output)).to eq('🎭 ⁵') }
      end

      context 'outside JetBrains' do
        before { stub(ENV).[]('TERMINAL_EMULATOR') { nil } }

        it('no space') { expect(fmt.strip(output)).to eq('🎭⁵') }
      end
    end

    describe 'active emoji' do
      let(:output) { emoji_group('🎭', 5, true, green) }
      let(:plain) { fmt.strip(output) }
      let(:on_yellow) { emoji_group('🎭', 5, true, yellow) }
      let(:on_red) { emoji_group('🎭', 5, true, red) }

      it('formats the count') { expect(plain).to match(/🎭 *⁵/) }
      it('includes background color') { expect(output).to include(bg_green) }
      it('uses black text on yellow') { expect(on_yellow).to include("\e[30m") }
      it('uses yellow background') { expect(on_yellow).to include(bg_yellow) }
      it('uses red background') { expect(on_red).to include(bg_red) }
      it('white text on green') { expect(output).to include(white) }
      it('white text on red') { expect(on_red).to include(white) }

      context 'in JetBrains' do
        before { stub(ENV).[]('TERMINAL_EMULATOR') { 'JetBrains-JediTerm' } }

        it('adds a space') { expect(fmt.strip(output)).to eq('🎭 ⁵') }
      end

      context 'outside JetBrains' do
        before { stub(ENV).[]('TERMINAL_EMULATOR') { nil } }

        it('no space') { expect(fmt.strip(output)).to eq('🎭⁵') }
      end
    end

    describe 'superscript of the count' do
      def count_text(count)
        fmt.strip(emoji_group('🎭', count, false, green))
      end

      {
        'handles string count' => ['⁹⁺', '⁹⁺'],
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
    {
      'removes ANSI codes' => ["\e[32mtest\e[0m", 'test'],
      'preserves non-ANSI text' => ['plain text', 'plain text'],
      'removes multiple ANSI codes' => ["\e[32m🎭\e[42m⁵\e[0m", '🎭⁵']
    }.each do |name, (input, wanted)|
      it(name) { expect(fmt.strip(input)).to eq(wanted) }
    end

    it('removes a bare reset') { expect(fmt.strip("\e[m")).to eq('') }
  end
end
