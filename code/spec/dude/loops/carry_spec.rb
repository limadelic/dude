require_relative '../../spec_helper'
require_relative '../../../lib/dude/loops/carry'

module Dude
  module Loops
    class Carry
      describe Carry do
        let(:line) { "#{MARK} is not JSON" }
        let(:found) { described_class.carry?(line) }

        it('is no carry for text that is no JSON') { expect(found).to be false }
      end
    end
  end
end
