require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/talk/loops/carry'

module Dude
  module Dudes
    describe Talk::Loops::Carry do
      let(:line) { "#{Talk::Loops::Carry::MARK} is not JSON" }
      let(:found) { described_class.carry?(line) }

      it('is no carry for text that is no JSON') { expect(found).to be false }
    end
  end
end
