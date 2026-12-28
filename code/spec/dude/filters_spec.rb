require_relative '../spec_helper'
require_relative '../../lib/dude/filters'
require_relative '../../lib/dude/loops/nag_list'

module Dude
  describe Filters, '.sources' do
    let(:nags) { described_class.sources['nags'] }

    it('reads the real nags source') { expect(nags.class).to be Loops::NagList }
  end
end
