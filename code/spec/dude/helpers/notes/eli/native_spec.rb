require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/helpers/notes/eli/native'

describe Dude::Helpers::Notes::Eli::Native do
  let(:eli) { Object.new }
  let(:sut) { described_class.new('pr', eli) }

  describe '#call' do
    before { stub(eli).lint(['pr']) { 1 } }

    it('gives the code of the elint run') { expect(sut.call).to eq 1 }
  end

  context 'with no eli given' do
    let(:native) { described_class.new('pr') }

    before { mock(Dude::Eli).lint(['pr']) { 1 } }

    it('runs the word through Dude::Eli') do
      expect(native.call).to eq 1
    end
  end
end
