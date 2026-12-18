require_relative '../../spec_helper'
require_relative '../../../lib/dude/silo/session_colors'

backgrounds = {
  'red' => '41', 'green' => '42', 'yellow' => '43', 'blue' => '44',
  'purple' => '45', 'cyan' => '46', 'orange' => '48;5;208',
  'pink' => '48;5;205'
}

describe Dude::Silo::SessionColors do
  let(:sut) { described_class.new(jobs) }
  let(:jobs) { [job] }
  let(:job) do
    { sessionId: 'sid-1', resumeSessionId: 'sid-0', color: color }
  end
  let(:color) { 'red' }
  let(:name) { 'nag' }
  let(:plain) { "  #{name}" }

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

  context 'with a session that matches no job' do
    it 'paints the name plain' do
      expect(sut.paint(name, 'sid-9')).to eq(plain)
    end
  end

  context 'with a session matched by sessionId' do
    it 'paints the name black on the job color' do
      expect(sut.paint(name, 'sid-1')).to eq(painted('30;41'))
    end
  end

  context 'with a session matched by resumeSessionId' do
    it 'paints the name black on the job color' do
      expect(sut.paint(name, 'sid-0')).to eq(painted('30;41'))
    end
  end
end
