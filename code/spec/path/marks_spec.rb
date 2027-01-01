module Spec
  module Path
    describe Marks do
      let(:home) { '/fake/home' }
      let(:word) { '@@HOME@@' }
      let(:marks) { Marks.new(home) }
      let(:text) { "export PATH=\"#{home}/bin\"\n" }
      let(:marked) { "export PATH=\"#{word}/bin\"\n" }
      let(:twice) { "# #{home}\n#{text}" }
      let(:both) { "# #{word}\n#{marked}" }
      let(:none) { "export PATH=\"/usr/bin\"\n" }

      it('marks the home') { expect(marks.mark(text)).to eq(marked) }
      it('marks the home twice') { expect(marks.mark(twice)).to eq(both) }
      it('puts the home back') { expect(marks.unmark(marked)).to eq(text) }
      it('puts the home back twice') { expect(marks.unmark(both)).to eq(twice) }
      it('keeps a text with no home') { expect(marks.mark(none)).to eq(none) }
    end
  end
end
