require_relative '../spec_helper'
require_relative '../../lib/cuke/status_line'
require_relative '../../lib/cuke/status_line_result'
require_relative '../../lib/dude/status_line/format'

describe Cuke::StatusLine do
  def section_of(cleaned, raw = '')
    Cuke::StatusLineResult::Section.new(raw, cleaned)
  end

  describe '.verify_content' do
    let(:models) { '🐸⁴[🎸³]🎭³' }

    def verify(cleaned, expected)
      described_class.verify_content(section_of(cleaned), expected)
    end

    it 'passes on the exact segment' do
      expect { verify(models, models) }.not_to raise_error
    end

    it 'fails when the segment has an extra character' do
      expect { verify("#{models}!", models) }.to raise_error(/Expected/)
    end

    it 'fails when the expected text is only a part of the segment' do
      expect { described_class.verify_content(section_of(models), '🎭³') }
        .to raise_error(/Expected/)
    end
  end

  describe '.check colour' do
    it 'fails on a wrong colour' do
      yellow = section_of('🎭³', "\e[33m🎭³\e[0m")
      expect { described_class.check(yellow, '🎭³', 'red') }
        .to raise_error(/Expected color red/)
    end
  end
end
