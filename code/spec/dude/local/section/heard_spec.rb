require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/section/heard'

module Dude
  module Local
    describe Section::Heard do
      let(:all) { described_class::ALL }

      it('hears fork') { expect(all[:fork]).to be(Section::Fork) }
      it('hears forks') { expect(all[:forks]).to be(Section::Writer) }
      it('hears unfork') { expect(all[:unfork]).to be(Section::Unfork) }
      it('hears rename') { expect(all[:rename]).to be(Section::Rename) }
    end
  end
end
