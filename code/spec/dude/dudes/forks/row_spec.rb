require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/forks/row'

describe Dude::Dudes::Forks::Row do
  include RR::DSL

  let(:dude) { Object.new }
  let(:dom) { 'fig' }
  let(:sut) { described_class.new('otter ⑂ kit', dude, 'kit') }
  let(:writer) { Object.new }
  let(:row) { { 'dom' => 'fig', 'parent' => 'otter', 'fork' => 'kit' } }

  before do
    stub(dude).name { 'otter' }
    stub(dude).dom { dom }
    stub(Dude::Dudes::Roster).new { writer }
  end

  it 'adds the row with no id' do
    mock(writer).add('silos', 'otter ⑂ kit', row)
    sut.hold
  end

  it 'adds the row with the id of the fork' do
    mock(writer).add('silos', 'otter ⑂ kit', row.merge('id' => 'k9'))
    sut.seat('k9')
  end

  it 'drops the row' do
    mock(writer).drop('silos', 'otter ⑂ kit')
    sut.drop
  end

  context 'when the parent has no dom' do
    let(:dom) { nil }

    it 'adds the row with no dom key' do
      mock(writer).add('silos', 'otter ⑂ kit', row.except('dom'))
      sut.hold
    end
  end
end
