require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/forks/steps'

describe Dude::Dudes::Forks::Steps do
  include RR::DSL

  let(:sut) { described_class.new(dude, row, local, session) }
  let(:dude) { Object.new }
  let(:row) { Object.new }
  let(:local) { Object.new }
  let(:session) { Object.new }
  let(:place) { Object.new }

  before do
    stub(Dude::Dudes::Forks::Place).new('k9', dude) { place }
    mock(row).hold.ordered
    mock(local).make.ordered
    mock(session).start { 'k9' }.ordered
    mock(row).seat('k9').ordered
    mock(session).wait('k9').ordered
    mock(place).call.ordered
  end

  it 'runs the steps in their order' do
    sut.call
  end
end
