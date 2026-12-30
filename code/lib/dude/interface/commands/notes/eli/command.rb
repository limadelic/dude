require_relative '../../../../terminal'
require_relative '../../../../filters'
require_relative '../../../grammar/sentence'
require_relative '../../../../local/checks/eli_check'
require_relative 'native'
require_relative 'local'
require_relative '../../../target/selection'
require_relative '../../../../helpers/usage'

module Dude
  module Interface
    module Commands
      module Notes
        module Eli
          class Command
            Grammar = Interface::Grammar
            Selection = Interface::Target::Selection
            include Helpers::Usage
            include Grammar
            NAMED = Filters::NAMED
            EliCheck = Local::Checks::EliCheck

            def self.shapes = [['global'], ['pr'], ['local'], []]
            def self.tail = { 'local' => [:name] }

            def initialize(words, registry)
              @words = words
              @registry = registry
            end

            def call
              return lint(lint_words) if lint?
              return usage unless native?
              return local if sentence.words.first == 'local'

              Terminal.exit Native.new(sentence.words.first).call
            end

            private

            def sentence = @sentence ||= Sentence.new(@words)

            def native?
              sentence.filters.empty?
            end

            def lint? = sentence.words.empty? || set_local? || tail_local?

            def lint_words
              return [NAMED, sentence.words.last] if tail_local?
              return @words[0...-1] if set_local?

              @words
            end

            def set_local?
              sentence.words == ['local'] && sentence.filters.any?
            end

            def tail_local?
              sentence.filters.empty? && sentence.words.size == 2
            end

            def lint(words)
              blocks = Selection.new(words, @registry).blocks
              check = EliCheck.new(blocks, @registry.roster)
              Terminal.puts check.lines
              Terminal.exit 1 if check.failed?
            end

            def local
              Terminal.exit Local.new(@registry).call
            end
          end
        end
      end
    end
  end
end
