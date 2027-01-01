require_relative '../../../terminal'
require_relative '../../../refusal'
require_relative '../../grammar/sentence'
require_relative '../../grammar/entry/sentence_command'
require_relative '../../filters'
require_relative '../../commands'
require_relative '../notes/section_command'

module Dude
  module Interface
    module Commands
      module Acts
        class MigosEach
          Grammar = Interface::Grammar
          Sentence = Grammar::Sentence
          SentenceCommand = Grammar::Entry::SentenceCommand
          SectionCommand = Notes::SectionCommand
          COMMANDS = Interface::Commands::COMMANDS
          MESSAGE = Interface::Commands::MESSAGE
          HINT = 'type: dude migos todo'
          REFUSED = %w[rm -rm off mv new migos]
          NAMED_BARE = %w[color timeout]
          include Filters

          def initialize(names, words, registry, runner = SentenceCommand)
            @names = names
            @words = words
            @registry = registry
            @runner = runner
            @failed = false
          end

          def call
            refuse_word if unknown?
            run_all
            Terminal.exit 1 if @failed
          end

          private

          def run_all
            @names.each do |name|
              Terminal.puts SectionCommand.heading(name, session(name)) if bare?
              run(name)
            end
          end

          def unknown?
            sentence = Sentence.new(@words)
            sentence.filters.any? || sentence.command == MESSAGE ||
              !COMMANDS.key?(sentence.command) || refused?(sentence.command)
          end

          def refused?(command)
            REFUSED.include?(command) || numbered? || bare_cat?
          end

          def bare_cat? = @words == %w[cat]

          def numbered?
            %w[rm set].include?(@words[1]) && @words[2]&.match?(/\A\d+\z/)
          end

          def refuse_word
            raise Refusal, "#{@words.join(' ')} does not run for migos, #{HINT}"
          end

          def run(name)
            @runner.new([NAMED, name, *@words], @registry).call
          rescue Refusal => e
            fail_with(e.message)
          rescue SystemExit
            @failed = true
          end

          def bare? = @words.size == 1 && NAMED_BARE.include?(@words.first)

          def session(name) = @registry.roster.dig(name, 'id')

          def fail_with(text)
            Terminal.puts text
            @failed = true
          end
        end
      end
    end
  end
end
