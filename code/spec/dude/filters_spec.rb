require_relative '../spec_helper'
require_relative '../../lib/dude/filters'
require_relative '../../lib/dude/dudes/talk/loops/nag_list'

module Dude
  describe Filters, '.sources' do
    let(:nags) { described_class.sources['nags'] }

    it('reads the real nags source') do
      expect(nags.class).to be Dudes::Talk::Loops::NagList
    end
  end
end
