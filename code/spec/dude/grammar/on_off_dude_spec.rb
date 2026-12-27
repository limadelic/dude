require_relative '../../spec_helper'
require_relative '../../../lib/dude/grammar/on_off_dude'

describe Dude::Grammar::OnOffDude do
  include RR::DSL

  let(:registry) { Object.new }
  let(:at) { Object.new }
  let(:on_off) { described_class.new(registry, [], at) }
  let(:taken) { on_off.taken?(%w[eli], '-rm', []) }

  before do
    stub(registry).roster { {} }
    stub(registry).removed { ['eli'] }
    stub(at).marked?(%w[eli]) { false }
  end

  it('does not take a removed eli as the lint') { expect(taken).to be(false) }
end
