require_relative '../sentence'
require_relative '../../commands'
require_relative '../../bar'
require_relative '../../commands/notes/global'
require_relative '../../hooks'
require_relative '../../pomo/phase'
require_relative '../command_shapes'
require_relative '../sentence_help'
require_relative '../../commands/transcript_command'
require_relative '../../../local/body'

module Dude
  module Interface
    module Grammar
      module Entry
        class BareCommand
          Grammar = Interface::Grammar
          include Dude::Interface::Commands::Notes
          include Commands
          Body = Local::Body
          SentenceHelp = Grammar::SentenceHelp
          FILTERS = Grammar::Sentence::FILTERS
          HOOKS_WORDS = Hooks::WORDS
          TranscriptCommand = Interface::Commands::TranscriptCommand
          MINUTES = Pomo::Phase::MINUTES
          SECTIONS = Body.words
          WORDS = {
            'bar' => ->(tail) { tail.all? { Bar.word?(_1) } },
            'local' => lambda do |tail|
              tail.size == 1 && SECTIONS.include?(tail[0])
            end,
            'cat' => ->(tail) { tail.size == 1 && SECTIONS.include?(tail[0]) },
            'pomo' => lambda do |tail|
              MINUTES.key?(tail.join(' '))
            end,
            'hooks' => lambda do |tail|
              tail.size == 1 && HOOKS_WORDS.include?(tail[0])
            end,
            'transcript' => ->(tail) { subs?(TranscriptCommand, tail) }
          }.freeze
          GONE = %w[dudes silos]

          def self.subs?(klass, tail) = klass.all_commands.key?(tail.first)

          def self.section?(args)
            new(Sentence.new(args)).global_word?
          end

          def initialize(sentence, global: Global.new)
            @sentence = sentence
            @global = global
          end

          def refused?
            @sentence.command == MESSAGE &&
              @sentence.filters.any? && command_word?(word) &&
              (known? || refusable?)
          end

          def unknown_word? = refused? && !known?

          def word = @sentence.words.first

          def gone? = GONE.include?(command)

          def global_word?
            return false unless word && tail.empty? && message?
            return false if @sentence.filters.any? || taken?(word)

            @global.section?([word], whole: true)
          end

          def run_global = @global.run([word])

          private

          def tail = @sentence.words.drop(1)

          def message? = @sentence.command == MESSAGE

          def taken?(word)
            command_word?(word) || FILTERS.key?(word)
          end

          def known?
            tail = @sentence.words.drop(1)
            return true if tail.empty?
            return in_global?(tail) if command == 'global'
            return WORDS[command].call(tail) if WORDS.key?(command)

            fits?(tail)
          end

          def in_global?(tail) = tail.size == 1 && @global.section?(tail)

          def lone?
            @sentence.words.size == 2 && command != 'global'
          end

          def refusable?
            lone? && word != MESSAGE && !SentenceHelp.line(word).nil?
          end

          def command = word

          def fits?(tail)
            params = parameters
            return false if rest?(params)

            tail.size <= params.size
          rescue NameError
            false
          end

          def parameters
            Cli.instance_method(command.tr('-', '_')).parameters
          end

          def rest?(params)
            params.any? { _1[0] == :rest }
          end

          def command_word?(word)
            return false if FILTERS.key?(word)

            COMMANDS.key?(word) ||
              Cli.all_commands.key?(word) ||
              Cli.map.key?(word)
          end
        end
      end
    end
  end
end
