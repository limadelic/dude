require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/locals/heard'

module Dude
  module Local
    describe Locals::Heard do
      let(:all) { described_class::ALL }

      it('hears fork') { expect(all[:fork]).to be(Locals::Fork) }
      it('hears forks') { expect(all[:forks]).to be(Locals::Writer) }
      it('hears unfork') { expect(all[:unfork]).to be(Locals::Unfork) }
      it('hears rename') { expect(all[:rename]).to be(Locals::Rename) }
    end
  end
end
