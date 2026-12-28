require_relative '../../spec_helper'
require 'dude/pomo/dice'

describe Dude::Pomo::Dice do
  include RR::DSL

  let(:texts) { Object.new }

  before { mock(texts).sample { 'GRIND' } }

  it('picks a text') { expect(described_class.pick(texts)).to eq 'GRIND' }
end
