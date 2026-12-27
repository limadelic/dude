require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/target/targets'

describe Dude::Helpers::Target::Targets do
  include RR::DSL

  let(:words) { %w[walter off] }
  let(:message) { 'failed: more than one dude named walter' }
  let(:registry) { Object.new }
  let(:selection) { Object.new }
  let(:agents) { Object.new }
  let(:rows) do
    [
      { 'name' => 'walter', 'sessionId' => 'a', 'state' => 'idle' },
      { 'name' => 'walter', 'sessionId' => 'b', 'state' => 'idle' }
    ]
  end

  before do
    stub(Dude::Helpers::Selection).new(words, registry) { selection }
    stub(selection).all_names.with_no_args { ['walter'] }
    stub(Dude::Loops::Agents).new.with_no_args { agents }
    stub(agents).rows('--all') { rows }
    dont_allow(Dude::Dudes::Aside).takeover(registry, words)
  end

  def value
    yield
  rescue Dude::Refusal => error
    error.message
  end

  def call = described_class.new(words, registry).call

  it('refuses two dudes with one name') { expect(value { call }).to eq message }
end
