require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/lists/session_colors'

backgrounds = {
  'red' => '48;2;255;110;110', 'green' => '42', 'yellow' => '48;2;255;215;0',
  'blue' => '48;2;95;175;255', 'purple' => '45', 'cyan' => '46',
  'orange' => '48;5;208', 'pink' => '48;5;205'
}

xterm = { '48;5;208' => [255, 135, 0], '48;5;205' => [255, 95, 175] }
rgb_of = lambda do |code|
  next xterm[code] if xterm.key?(code)

  code.match(/\A48;2;(\d+);(\d+);(\d+)\z/)&.captures&.map(&:to_i)
end
linear = ->(c) { c <= 0.03928 ? c / 12.92 : ((c + 0.055) / 1.055)**2.4 }
contrast = lambda do |rgb|
  lum = rgb.map { |channel| linear.call(channel / 255.0) }
  (0.2126 * lum[0] + 0.7152 * lum[1] + 0.0722 * lum[2] + 0.05) / 0.05
end

RSpec::Matchers.define :be_readable do
  match do |code|
    rgb = rgb_of.call(code)
    !rgb.nil? && contrast.call(rgb) >= 7.5
  end

  failure_message { |code| "#{code} is not readable on black" }
end

describe Dude::Dudes::Lists::SessionColors do
  let(:sut) { described_class.new(jobs) }
  let(:jobs) { [job] }
  let(:job) do
    { sessionId: 'sid-1', resumeSessionId: 'sid-0', color: color }
  end
  let(:color) { 'red' }
  let(:name) { 'nag' }
  let(:plain) { "  #{name}" }
  let(:codes) { Dude::Dudes::Lists::SessionColors::BACKGROUNDS.values }
  let(:themed) { %w[42 45 46] }
  let(:fixed) { codes - themed }

  it('keeps fixed colors readable') { expect(fixed).to all(be_readable) }

  def painted(code)
    "  \e[#{code}m#{name}\e[0m"
  end

  backgrounds.each do |shade, code|
    context "when the job color is #{shade}" do
      let(:color) { shade }

      it "paints the name black on #{code}" do
        expect(sut.paint(name, 'sid-1')).to eq(painted("30;#{code}"))
      end
    end
  end

  context 'with an unknown color' do
    let(:color) { 'mauve' }

    it 'paints the name plain' do
      expect(sut.paint(name, 'sid-1')).to eq(plain)
    end
  end

  context 'with no color' do
    let(:color) { nil }

    it 'paints the name plain' do
      expect(sut.paint(name, 'sid-1')).to eq(plain)
    end
  end

  context 'with a session that matches no job' do
    it 'paints the name plain' do
      expect(sut.paint(name, 'sid-9')).to eq(plain)
    end
  end

  context 'with a session matched by sessionId' do
    it 'paints the name black on the job color' do
      expect(sut.paint(name, 'sid-1')).to eq(painted('30;48;2;255;110;110'))
    end
  end

  context 'with a session matched by resumeSessionId' do
    it 'paints the name black on the job color' do
      expect(sut.paint(name, 'sid-0')).to eq(painted('30;48;2;255;110;110'))
    end
  end

  describe '#colored?' do
    context 'when the session has a known color' do
      it 'is true' do
        expect(sut.colored?('sid-1')).to be true
      end
    end

    context 'when the session has the default color' do
      let(:color) { 'default' }

      it 'is false' do
        expect(sut.colored?('sid-1')).to be false
      end
    end

    context 'when the session matches no job' do
      it 'is false' do
        expect(sut.colored?('sid-9')).to be false
      end
    end
  end

  describe '#live' do
    let(:color) { 'green' }
    let(:row) { { 'name' => 'nag', 'sessionId' => 'sid-1', 'pid' => 4003 } }

    it 'paints the name bold on top of the color' do
      expect(sut.live(row)).to eq("  \e[30;42m\e[1mnag\e[0m")
    end

    it 'gives the name plain when the row has no pid' do
      expect(sut.live(row.except('pid'))).to eq(plain)
    end
  end

  describe '#row_colored?' do
    let(:data) { { 'id' => 'sid-1' } }
    let(:live) { nil }

    context 'when the dude is not live' do
      it 'checks the id in the roster' do
        expect(sut.row_colored?(data, live)).to be true
      end
    end

    context 'when the dude is live' do
      let(:data) { { 'id' => 'sid-9' } }
      let(:live) { { 'sessionId' => 'sid-1' } }

      it 'checks the live session' do
        expect(sut.row_colored?(data, live)).to be true
      end
    end
  end

  describe '#roster_line' do
    include RR::DSL

    let(:sut) { described_class.new(jobs, parked) }
    let(:jobs) { [] }
    let(:parked) { Object.new }
    let(:parked_rows) { {} }
    let(:data) { { 'id' => 'sid-1' } }

    before { stub(parked).read { parked_rows } }

    context 'when the dude has no row and is not off' do
      it 'prints its name struck through' do
        expect(sut.roster_line(name, data, nil)).to eq("  \e[9mnag\e[0m")
      end
    end

    context 'when the dude is live with a color and a pid' do
      let(:jobs) { [{ sessionId: 'sid-2', color: 'green' }] }
      let(:live) { { 'sessionId' => 'sid-2', 'pid' => 4001 } }

      it 'paints its name on the color of the session' do
        expect(sut.roster_line(name, data, live)).to eq(painted('30;42'))
      end

      context 'when the color is red' do
        let(:jobs) { [{ sessionId: 'sid-2', color: 'red' }] }
        let(:red) { painted('30;48;2;255;110;110') }

        it 'paints its name on red' do
          expect(sut.roster_line(name, data, live)).to eq(red)
        end
      end
    end

    context 'when the dude is gone with a color' do
      let(:jobs) { [{ sessionId: 'sid-1', color: 'green' }] }
      let(:struck) { "  \e[30;42m\e[9mnag\e[0m" }

      it 'strikes its name on top of the color' do
        expect(sut.roster_line(name, data, nil)).to eq(struck)
      end

      context 'when the color is red' do
        let(:jobs) { [{ sessionId: 'sid-1', color: 'red' }] }
        let(:struck) { "  \e[30;48;2;255;110;110m\e[9mnag\e[0m" }

        it 'strikes its name on red' do
          expect(sut.roster_line(name, data, nil)).to eq(struck)
        end
      end
    end

    context 'when the dude is done with a color and no pid' do
      let(:jobs) { [{ sessionId: 'sid-1', color: 'red' }] }
      let(:live) { { 'sessionId' => 'sid-1', 'state' => 'done' } }

      it 'prints its name plain' do
        expect(sut.roster_line(name, data, live)).to eq(plain)
      end
    end

    context 'when the dude is stopped with a color and no pid' do
      let(:jobs) { [{ sessionId: 'sid-1', color: 'red' }] }
      let(:live) { { 'sessionId' => 'sid-1', 'state' => 'stopped' } }

      it 'prints its name plain' do
        expect(sut.roster_line(name, data, live)).to eq(plain)
      end
    end

    context 'when the dude is off' do
      let(:parked_rows) { { 'nag' => { 'id' => 'sid-1' } } }

      it 'prints its name plain' do
        expect(sut.roster_line(name, data, nil)).to eq(plain)
      end
    end

    context 'when the dude is off with a color' do
      let(:jobs) { [{ sessionId: 'sid-1', color: 'green' }] }
      let(:parked_rows) { { 'nag' => { 'id' => 'sid-1' } } }
      let(:green) { "  \e[30;42mnag\e[0m" }
      let(:line) { sut.roster_line(name, data, nil) }

      it('paints its off name on the color') { expect(line).to eq(green) }
    end

    context 'when the dude is off and removed' do
      let(:parked_rows) { { 'nag' => { 'id' => 'sid-1' } } }
      let(:data) { { 'id' => 'sid-1', 'removed' => true } }

      it 'prints its name struck through' do
        expect(sut.roster_line(name, data, nil)).to eq("  \e[9mnag\e[0m")
      end
    end
  end

  describe '#roster_line with the default parked' do
    include RR::DSL

    let(:sut) { described_class.new(jobs) }
    let(:parked) { Object.new }
    let(:data) { { 'id' => 'sid-1' } }
    let(:line) { sut.roster_line(name, data, nil) }
    let(:red) { painted('30;48;2;255;110;110') }

    before do
      mock(Dude::Dudes::Sleep::Parked).new { parked }
      stub(parked).read { { 'nag' => { 'id' => 'sid-1' } } }
    end

    it('paints the off name on the job color') { expect(line).to eq(red) }
  end
end
