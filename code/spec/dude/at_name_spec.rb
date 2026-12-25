require_relative '../spec_helper'
require_relative '../../lib/dude/at_name'
require_relative '../../lib/dude/dudes/claude'

describe Dude::AtName do
  include RR::DSL

  let(:sut) { described_class.new(%w[new rm], []) }

  it 'refuses a bare command word before any claude call' do
    dont_allow(Dude::Dudes::Claude).run(anything, anything)
    expect_abort("failed: rm is a command, use @rm\n") { sut.special }
  end
end
