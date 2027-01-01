require_relative '../../../spec_helper'
require 'dude/local/gate/sort'

module Dude
  module Local
    module Gate
      describe Sort do
        def targets(*args) = described_class.new(args).targets

        let(:path) { 'silos/kent/CLAUDE.local.md' }

        it('keeps the path') { expect(targets("-o#{path}")).to eq([path]) }
        it { expect(targets('-o', path)).to eq([path]) }
        it { expect(targets('--output', path)).to eq([path]) }
        it { expect(targets("--output=#{path}")).to eq([path]) }
        it { expect(targets('status')).to eq([]) }
      end
    end
  end
end
