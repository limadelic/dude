require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/role'

describe Dude::Local::Role do
  include RR::DSL

  let(:sut) { described_class.new(file) }
  let(:file) { '/fixture/silo/CLAUDE.local.md' }

  describe '#text' do
    before { stub(File).read(file) { "# silo\n\n- role: keeps the nest\n" } }

    it 'takes the text after the role mark' do
      expect(sut.text).to eq('keeps the nest')
    end

    context 'when the file has no role line' do
      before { stub(File).read(file) { "# silo\n\n- dew: /fixture/dew.md\n" } }

      it 'takes nothing' do
        expect(sut.text).to be_nil
      end
    end

    context 'when there is no path' do
      let(:file) { nil }

      it 'takes nothing' do
        expect(sut.text).to be_nil
      end
    end
  end
end
