require_relative '../../spec_helper'
require_relative '../../../lib/dude/interface/registry'

module Dude
  module Interface
    describe Registry do
      let(:loaded) { Registry::LOADED }

      it('is a roster reader') { expect(loaded).to be_a Registry::Reader }
    end
  end
end
