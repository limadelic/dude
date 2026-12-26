require_relative '../../spec_helper'
require_relative '../../../lib/dude/grammar/everybody'

describe Dude::Grammar::Everybody do
  [
    ['ls', true],
    ['ls ls', true],
    ['*', true],
    ['ls *', true],
    ['ls -forks', true],
    ['-forks', true],
    ['-*finch*', true],
    ['*?', true],
    ['?*', true],
    ['**?', true],
    ['?', false],
    ['ls -*finch*', true],
    ['forks', false],
    ['idols -forks', false],
    ['*finch', false],
    ['ls *finch', false],
    ['dom fig', false],
    ['nags', false],
    ['ls nags', false],
    ['', false]
  ].each do |text, wide|
    it "says #{text.inspect} is #{wide ? 'everybody' : 'narrowed'}" do
      terms = Dude::Grammar::Sentence.new(text.split).terms
      expect(described_class.new(terms).call).to eq(wide)
    end
  end
end
