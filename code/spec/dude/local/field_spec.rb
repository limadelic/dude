require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/field'

describe Dude::Local::Field do
  include RR::DSL

  let(:sut) { described_class.new(file, 'role') }
  let(:file) { '/fixture/silo/CLAUDE.local.md' }

  describe '#text' do
    before { stub(files).text(file) { "# silo\n\n- role: keeps the nest\n" } }

    it 'takes the text after the key' do
      expect(sut.text).to eq('keeps the nest')
    end

    context 'when the file has no line of the key' do
      before { stub(files).text(file) { "# silo\n\n- dew: /fixture/dew.md\n" } }

      it 'takes nothing' do
        expect(sut.text).to be_nil
      end
    end

    context 'when the file has the key in another line' do
      let(:sut) { described_class.new(file, 'gig') }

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
