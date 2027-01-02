require_relative '../features/support/run/compare_rules'

module Spec
  RSpec.describe CompareRules do
    describe 'STRUCK_MARK' do
      let(:mark) { CompareRules::STRUCK_MARK }

      it 'keeps a lone tilde as plain text' do
        expect(mark.match?("~\n")).to be(false)
      end

      it 'keeps a lone tilde with spaces as plain text' do
        expect(mark.match?("~  \n")).to be(false)
      end

      it 'reads a tilde and a name as a struck row' do
        expect(mark.match?("~name\n")).to be(true)
      end

      it 'reads a tilde and a spaced name as a struck row' do
        expect(mark.match?("~ name\n")).to be(true)
      end

      it 'keeps a tilde path as plain text' do
        expect(mark.match?("~/path\n")).to be(false)
      end
    end
  end
end
