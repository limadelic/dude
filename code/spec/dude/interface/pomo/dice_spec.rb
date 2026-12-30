require_relative '../../../spec_helper'
require 'dude/interface/pomo/dice'

module Dude
  module Interface
    module Pomo
      describe Dice do
        let(:texts) { ['GRIND', 'REST'] }
        subject(:pick) { described_class.pick(texts) }

        before { stub(texts).sample { 'REST' } }

        it('picks what sample gives') { expect(pick).to eq 'REST' }
      end
    end
  end
end
