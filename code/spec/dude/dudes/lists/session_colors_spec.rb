require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/lists/session_colors'

colors = Dude::Dudes::Lists::SessionColors::BACKGROUNDS
homes = {
  'red' => '48;2;255;110;110', 'green' => '42', 'yellow' => '48;2;255;215;0',
  'blue' => '48;2;95;175;255', 'purple' => '45', 'cyan' => '46',
  'orange' => '48;5;208', 'pink' => '48;5;205'
}
xterm = {
  '42' => [0, 205, 0],
  '45' => [205, 0, 205],
  '46' => [0, 205, 205],
  '48;5;208' => [255, 135, 0],
  '48;5;205' => [255, 95, 175]
}
rgb_of = lambda do |code|
  next xterm[code] if xterm.key?(code)

  code.match(/\A48;2;(\d+);(\d+);(\d+)\z/)&.captures&.map(&:to_i)
end
linear = ->(c) { c <= 0.03928 ? c / 12.92 : ((c + 0.055) / 1.055)**2.4 }
contrast = lambda do |rgb|
  lum = rgb.map { |channel| linear.call(channel / 255.0) }
  (0.2126 * lum[0] + 0.7152 * lum[1] + 0.0722 * lum[2] + 0.05) / 0.05
end

limits = Hash.new(7.5).merge('purple' => 4.4)

RSpec::Matchers.define :be_readable do |limit|
  match do |code|
    rgb = rgb_of.call(code)
    !rgb.nil? && contrast.call(rgb) >= limit
  end

  failure_message { |code| "#{code} is not readable on black" }
end

describe Dude::Dudes::Lists::SessionColors do
  include RR::DSL

  let(:sut) { described_class.new(jobs) }
  let(:jobs) { [job] }
  let(:job) do
    { sessionId: 'sid-1', resumeSessionId: 'sid-0', color: color }
  end
  let(:color) { 'red' }
  let(:name) { 'nag' }
  let(:plain) { "  #{name}" }
  let(:session) { 'sid-1' }
  let(:shown) { sut.paint(name, session) }

  colors.each do |shade, code|
    it("keeps #{shade} readable") { expect(code).to be_readable(limits[shade]) }
  end

  def painted(code)
    "  \e[#{code}m#{name}\e[0m"
  end

  homes.each do |shade, code|
    context "when the job color is #{shade}" do
      let(:color) { shade }
      let(:wanted) { painted("30;#{code}") }

      it("paints the name black on #{code}") { expect(shown).to eq(wanted) }
    end
  end

  context 'with an unknown color' do
    let(:color) { 'mauve' }

    it('paints an unknown color plain') { expect(shown).to eq(plain) }
  end

  context 'with no color' do
    let(:color) { nil }

    it('paints no color plain') { expect(shown).to eq(plain) }
  end

  context 'with a session that matches no job' do
    let(:session) { 'sid-9' }

    it('paints an unmatched session plain') { expect(shown).to eq(plain) }
  end

  context 'with a session matched by sessionId' do
    let(:wanted) { painted("30;#{colors['red']}") }

    it('paints a session id on the job color') { expect(shown).to eq(wanted) }
  end

  context 'with a session matched by resumeSessionId' do
    let(:session) { 'sid-0' }
    let(:wanted) { painted("30;#{colors['red']}") }

    it('paints a resume id on the job color') { expect(shown).to eq(wanted) }
  end

  describe '#colored?' do
    context 'when the session has a known color' do
      it('is true') { expect(sut.colored?('sid-1')).to be true }
    end

    context 'when the session has the default color' do
      let(:color) { 'default' }

      it('is false') { expect(sut.colored?('sid-1')).to be false }
    end

    context 'when the session matches no job' do
      it('is false') { expect(sut.colored?('sid-9')).to be false }
    end
  end

  describe '#live' do
    let(:color) { 'green' }
    let(:row) { { 'name' => 'nag', 'sessionId' => 'sid-1', 'pid' => 4003 } }
    let(:line) { sut.live(row) }
    let(:bold) { "  \e[30;#{colors['green']}m\e[1mnag\e[0m" }

    it('paints the name bold on top of the color') { expect(line).to eq(bold) }

    context 'when the row has no pid' do
      let(:row) { super().except('pid') }

      let(:wanted) { painted("30;#{colors['green']}") }

      it('paints the name on the color') { expect(line).to eq(wanted) }
    end
  end

  describe '#row_colored?' do
    let(:data) { { 'id' => 'sid-1' } }
    let(:live) { nil }
    let(:checked) { sut.row_colored?(data, live) }

    context 'when the dude is not live' do
      it('checks the id in the roster') { expect(checked).to be true }
    end

    context 'when the dude is live' do
      let(:data) { { 'id' => 'sid-9' } }
      let(:live) { { 'sessionId' => 'sid-1' } }

      it('checks the live session') { expect(checked).to be true }
    end
  end

  describe '#roster_line' do
    let(:sut) { described_class.new(jobs, parked) }
    let(:jobs) { [] }
    let(:parked) { Object.new }
    let(:parked_rows) { {} }
    let(:data) { { 'id' => 'sid-1' } }
    let(:live) { nil }
    let(:line) { sut.roster_line(name, data, live) }

    before { stub(parked).read { parked_rows } }

    context 'when the dude has no row and is not off' do
      let(:struck) { "  \e[2;9mnag\e[0m" }

      it('prints its name struck through') { expect(line).to eq(struck) }
    end

    context 'when the dude is live with a color and a pid' do
      let(:jobs) { [{ sessionId: 'sid-2', color: 'green' }] }
      let(:live) { { 'sessionId' => 'sid-2', 'pid' => 4001 } }
      let(:wanted) { painted("30;#{colors['green']}") }

      it('paints the name on the color') { expect(line).to eq(wanted) }

      context 'when the color is red' do
        let(:jobs) { [{ sessionId: 'sid-2', color: 'red' }] }
        let(:wanted) { painted("30;#{colors['red']}") }

        it('paints the name on red') { expect(line).to eq(wanted) }
      end
    end

    context 'when the dude is gone with a color' do
      let(:jobs) { [{ sessionId: 'sid-1', color: 'green' }] }
      let(:struck) { "  \e[30;#{colors['green']}m\e[2;9mnag\e[0m" }

      it('strikes the name on the color') { expect(line).to eq(struck) }

      context 'when the color is red' do
        let(:jobs) { [{ sessionId: 'sid-1', color: 'red' }] }
        let(:struck) { "  \e[30;#{colors['red']}m\e[2;9mnag\e[0m" }

        it('strikes the name on red') { expect(line).to eq(struck) }
      end
    end

    context 'when the dude is done with a color and no pid' do
      let(:jobs) { [{ sessionId: 'sid-1', color: 'red' }] }
      let(:live) { { 'sessionId' => 'sid-1', 'state' => 'done' } }

      let(:wanted) { painted("30;#{colors['red']}") }

      it('paints a done dude on its color') { expect(line).to eq(wanted) }
    end

    context 'when the dude is stopped with a color and no pid' do
      let(:jobs) { [{ sessionId: 'sid-1', color: 'red' }] }
      let(:live) { { 'sessionId' => 'sid-1', 'state' => 'stopped' } }
      let(:wanted) { painted("30;#{colors['red']}") }

      it('paints a stopped dude on its color') { expect(line).to eq(wanted) }
    end

    context 'when the dude is off' do
      let(:parked_rows) { { 'nag' => { 'id' => 'sid-1' } } }

      it('paints an off dude plain') { expect(line).to eq(plain) }
    end

    context 'when the dude is off with a color' do
      let(:jobs) { [{ sessionId: 'sid-1', color: 'green' }] }
      let(:parked_rows) { { 'nag' => { 'id' => 'sid-1' } } }
      let(:green) { "  \e[30;#{colors['green']}mnag\e[0m" }

      it('paints its off name on the color') { expect(line).to eq(green) }
    end

    context 'when the dude is off and removed' do
      let(:parked_rows) { { 'nag' => { 'id' => 'sid-1' } } }
      let(:data) { { 'id' => 'sid-1', 'removed' => true } }
      let(:struck) { "  \e[2;9mnag\e[0m" }

      it('prints the name struck through') { expect(line).to eq(struck) }
    end
  end

  describe '#roster_line with the default parked' do
    let(:parked) { Object.new }
    let(:data) { { 'id' => 'sid-1' } }
    let(:line) { sut.roster_line(name, data, nil) }
    let(:red) { painted("30;#{colors['red']}") }

    before do
      mock(Dude::Dudes::Sleep::Parked).new { parked }
      stub(parked).read { { 'nag' => { 'id' => 'sid-1' } } }
    end

    it('paints the off name on the job color') { expect(line).to eq(red) }
  end
end
