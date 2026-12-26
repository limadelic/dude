require_relative '../../spec_helper'
require_relative '../../../lib/dude/grammar/section_name'

describe Dude::Grammar::SectionName do
  let(:sut) { described_class.new(words, registry) }
  let(:registry) { Struct.new(:roster, :doms).new(roster, {}) }
  let(:roster) { { 'lark ⑂ local' => {}, 'lark ⑂ trill' => {} } }

  describe '#call' do
    context 'when a command word is the short name of a fork' do
      let(:words) { %w[local todo] }

      it 'does not read the word as that fork' do
        expect(sut.call).to be_nil
      end
    end

    context 'when a short name is not a command word' do
      let(:words) { %w[trill todo] }

      it 'reads the word as that fork' do
        expect(sut.call).to eq ['@', 'lark', '⑂', 'trill', 'todo']
      end
    end
  end
end
