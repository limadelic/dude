require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/usage/disk/alert'

module Dude
  module Usage
    module Disk
      describe Alert do
        let(:alert) { described_class.new('size', '/fig', 7, 0, 'over 5.0 GB') }
        let(:line) { alert.line(Time.local(2026, 12, 5, 14, 5), 'walter') }
        let(:text) do
          "2026-12-05 14:05  /fig  7.000 GB  +0.000 GB  over 5.0 GB  walter\n"
        end

        it('has a key') { expect(alert.key).to eq('size|/fig') }

        it('is a line of the log') { expect(line).to eq(text) }
      end
    end
  end
end
