require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/helpers/notes/eli/native'

describe Dude::Helpers::Notes::Eli::Native do
  include RR::DSL

  let(:linter) { Object.new }
  let(:sut) { described_class.new('pr', linter) }

  describe '#call' do
    before { stub(linter).run(['pr']) { 1 } }

    it('gives the code of the elint run') { expect(sut.call).to eq 1 }
  end

  context 'with no linter given' do
    let(:native) { described_class.new('pr') }

    before { mock(Dude::Linter).run(['pr']) { 1 } }

    it('runs the word through Dude::Linter') { expect(native.call).to eq 1 }
  end
end
