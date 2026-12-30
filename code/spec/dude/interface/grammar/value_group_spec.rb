require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/interface/grammar/value_group'
require_relative '../../../../lib/dude/dudes/paint'
require_relative '../../../../lib/dude/claude/cli'

module Dude
  module Interface
    module Grammar
      describe ValueGroup do
        let(:group) { described_class.new('color', Dudes::Paint::COLOR) }

        {
          'a name before takes a value after' => [
            %w[kiwi], %w[green], [%w[kiwi], 'color', %w[green]]
          ],
          'a name before takes no value' =>
            [%w[kiwi], [], [%w[kiwi], 'color', []]],
          'a name before takes a word that is no value' =>
            [%w[kiwi], %w[x], nil],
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
          'three words after the verb are no group' =>
            [[], %w[kiwi green red], nil]
        }.each do |name, (before, after, expected)|
          it(name) { expect(group.call(before, after)).to eq(expected) }
        end

        context 'with the timeout pattern' do
          let(:timed) do
            described_class.new('timeout', ValueGroup::PATTERNS['timeout'])
          end

          {
            'a name before takes a minute after' => [
              %w[kiwi], %w[5], [%w[kiwi], 'timeout', %w[5]]
            ],
            'a name before takes a zero after' => [%w[kiwi], %w[0], nil],
            'a minute alone has no name' => [[], %w[5], nil],
            'a name and a minute after the verb' => [
              [], %w[kiwi 5], [%w[kiwi], 'timeout', %w[5]]
            ],
            'a name before takes off after' => [
              %w[kiwi], %w[off], [%w[kiwi], 'timeout', %w[off]]
            ],
            'a name and off after the verb' => [
              [], %w[kiwi off], [%w[kiwi], 'timeout', %w[off]]
            ]
          }.each do |name, (before, after, expected)|
            it(name) { expect(timed.call(before, after)).to eq(expected) }
          end
        end
      end
    end
  end
end
