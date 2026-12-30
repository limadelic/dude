require_relative '../../../spec_helper'
require 'dude/usage/spend/memory_checkpoint'

module Dude
  module Usage
    module Spend
      describe MemoryCheckpoint do
        let(:data) { { 'spent' => 3 } }
        let(:sut) { described_class.new(data) }

        it('reads back the data it got') { expect(sut.read).to eq data }
      end
    end
  end
end
