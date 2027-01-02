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

    describe 'same_rows?' do
      let(:sut) { Object.new.extend(CompareRules) }

      it 'fails a blank last line the printed text lacks' do
        expect(sut.same_rows?("a\n\n", 'a', __dir__)).to be(false)
      end

      it 'passes a line with its newline' do
        expect(sut.same_rows?("a\n", 'a', __dir__)).to be(true)
      end

      it 'passes two empty texts' do
        expect(sut.same_rows?('', '', __dir__)).to be(true)
      end
    end
  end
end
