require_relative '../../spec_helper'
require 'dude/pomo/dice'

module Dude
  module Pomo
    describe Dice do
      let(:texts) { ['GRIND'] }

      it('picks a text') { expect(described_class.pick(texts)).to eq 'GRIND' }
    end
  end
end
