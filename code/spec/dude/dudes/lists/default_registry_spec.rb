require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/lists/list'

describe Dude::Dudes::Lists::List do
  include RR::DSL

  let(:real) { Object.new }
  let(:agents) { Object.new }
  let(:store) { Object.new }

  before do
    mock(Dude::Transcript::DudeRegistry).new { real }
    mock(real).load
  end

  it('loads a DudeRegistry') { described_class.new(agents, store) }
end
