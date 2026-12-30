require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/interface/grammar/everybody'

module Dude
  module Interface
    module Grammar
      describe Everybody do
        def term(word)
          Object.new.tap do |row|
            stub(row).kind { word.delete_prefix('-') }
            stub(row).minus? { word.start_with?('-') }
          end
        end

        def terms(text) = text.split.map { |word| term(word) }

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
            expect(described_class.new(terms(text)).call).to eq(wide)
          end
        end
      end
    end
  end
end
