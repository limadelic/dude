require_relative '../../spec_helper'
require_relative '../../../lib/dude/loops/line'

describe Dude::Loops::Line do
  include RR::DSL

  describe '.first' do
    it 'gives the first line with text of a prompt of many lines' do
      expect(described_class.first("\n  \nping\npong")).to eq('ping')
    end
  end

  describe '.fit in a terminal' do
    before do
      stub($stdout).tty? { true }
      stub(Thor::Shell::Terminal).terminal_width { 4 }
    end

    it 'cuts the line to the width of the terminal' do
      expect(described_class.fit('ping pong')).to eq('ping')
    end
  end

  describe '.fit with no terminal' do
    before do
      stub($stdout).tty? { false }
      stub(Thor::Shell::Terminal).terminal_width { 4 }
    end

    it 'leaves the line whole' do
      line = 'ping pong ping pong'
      expect(described_class.fit(line)).to eq(line)
    end
  end
end
