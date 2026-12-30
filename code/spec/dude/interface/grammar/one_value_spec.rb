require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/interface/grammar/one_value'

module Dude
  module Interface
    module Grammar
      describe OneValue do
        {
          'a color that is no color is the usage' => [%w[color gren], true],
          'a color that is a color is no usage' => [%w[color green], false],
          'a minute that is no number is the usage' => [%w[timeout five], true],
          'a zero minute is the usage' => [%w[timeout 0], true],
          'a minute is no usage' => [%w[timeout 5], false],
          'a word after no value verb is no usage' => [%w[kiwi gren], false],
          'two words after a verb are no usage' => [%w[color gren red], false],
          'no words are no usage' => [[], false]
        }.each do |name, (rest, expected)|
          it(name) { expect(described_class.new(rest).usage?).to eq(expected) }
        end
      end
    end
  end
end
