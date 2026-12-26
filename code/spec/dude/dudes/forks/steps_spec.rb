require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/forks/steps'

describe Dude::Dudes::Forks::Steps do
  include RR::DSL

  let(:sut) { described_class.new(look, row, local, session) }
  let(:look) { Object.new }
  let(:row) { Object.new }
  let(:local) { Object.new }
  let(:session) { Object.new }

  before do
    mock(row).hold.ordered
    mock(local).make.ordered
    mock(session).start { 'k9' }.ordered
    mock(row).seat('k9').ordered
    mock(session).wait('k9').ordered
    mock(look).call('k9').ordered
  end

  it 'runs the steps in their order' do
    sut.call
  end
end
