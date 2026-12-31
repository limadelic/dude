require_relative '../../../spec_helper'
require 'dude/local/gate/sort'

module Dude
  module Local
    module Gate
      describe Sort do
        def targets(*args) = described_class.new(args).targets

        let(:path) { 'silos/kent/CLAUDE.local.md' }

        it('keeps the path') { expect(targets("-o#{path}")).to eq([path]) }
      end
    end
  end
end
