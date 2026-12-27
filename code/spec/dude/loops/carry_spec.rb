require_relative '../../spec_helper'
require_relative '../../../lib/dude/loops/carry'

describe Dude::Loops::Carry do
  let(:line) { "#{described_class::MARK} is not JSON" }
  let(:found) { described_class.carry?(line) }

  it('is no carry for text that is no JSON') { expect(found).to be false }
end
