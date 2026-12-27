require_relative '../../spec_helper'
require_relative '../../../lib/dude/grammar/value_group'
require_relative '../../../lib/dude/dudes/paint'

describe Dude::Grammar::ValueGroup do
  let(:group) { described_class.new('color', Dude::Dudes::Paint::COLOR) }

  {
    'a name before takes a value after' => [
      %w[kiwi], %w[green], [%w[kiwi], 'color', %w[green]]
    ],
    'a name before takes no value' => [%w[kiwi], [], [%w[kiwi], 'color', []]],
    'a name before takes a word that is no value' => [%w[kiwi], %w[x], nil],
    'a name before takes two values after' => [
      %w[kiwi], %w[green red], nil
    ],
    'a value alone has no name' => [[], %w[green], nil],
    'a word alone after the verb is the name' => [
      [], %w[kiwi], [%w[kiwi], 'color', []]
    ],
    'a name and a value after the verb' => [
      [], %w[kiwi green], [%w[kiwi], 'color', %w[green]]
    ],
    'a name and a word that is no value after the verb' => [
      [], %w[kiwi x], nil
    ],
    'a bare verb is no group' => [[], [], nil],
    'three words after the verb are no group' => [[], %w[kiwi green red], nil]
  }.each do |name, (before, after, expected)|
    it(name) { expect(group.call(before, after)).to eq(expected) }
  end
end
