require_relative '../sentence'
require_relative '../commands'
require_relative '../bar'
require_relative '../global'
require_relative '../hooks'
require_relative '../command_shapes'
require_relative '../sentence_help'
require_relative 'transcript_command'

module Dude
  module Helpers
    class BareCommand
      SENT = %w[ask tell reply].freeze
      NO_NAME = %w[pub sub unpub abided]
      SECTIONS = Local::Body::HEADINGS.keys.freeze
      WORDS = {
        'bar' => ->(tail) { tail.all? { Dude::Bar::WORDS.include?(_1) } },
        'local' => ->(tail) { tail.size == 1 && SECTIONS.include?(tail[0]) },
        'cat' => ->(tail) { tail.size == 1 && SECTIONS.include?(tail[0]) },
        'global' => lambda do |tail|
          tail.size == 1 && Dude::Global.new.section?(tail)
        end,
        'news' => ->(tail) { CommandShapes.numbers?(tail) },
        'hooks' => lambda do |tail|
          tail.size == 1 && Dude::Hooks::WORDS.include?(tail[0])
        end,
        'transcript' => ->(tail) { subs?(TranscriptCommand, tail) }
      }.freeze
      GONE = %w[dudes silos]

      def self.subs?(klass, tail) = klass.all_commands.key?(tail.first)

      def initialize(sentence)
        @sentence = sentence
      end

      def refused?
        @sentence.command == Commands::MESSAGE &&
          @sentence.filters.any? && command_word?(word) &&
          (known? || lone_with_help?)
      end

      def unknown_word? = refused? && !known?

      def word = @sentence.words.first

      def gone? = GONE.include?(command)

      private

      def known?
        tail = @sentence.words.drop(1)
        return true if NO_NAME.include?(command) || tail.empty?
        return WORDS[command].call(tail) if WORDS.key?(command)

        fits?(tail)
      end

      def lone?
        @sentence.words.size == 2 && command != 'global'
      end

      def lone_with_help?
        lone? && !Dude::SentenceHelp.line(word).nil?
      end

      def command = Dude::Helpers::Cli.map.fetch(word, word)

      def fits?(tail)
        params = parameters
        return false if rest?(params)

        tail.size.between?(params.count { _1[0] == :req }, params.size)
      rescue NameError
        false
      end

      def parameters
        Dude::Helpers::Cli.instance_method(command.tr('-', '_')).parameters
      end

      def rest?(params)
        params.any? { |kind, name| kind == :rest || name == :name }
      end

      def command_word?(word)
        return false if SENT.include?(word)
        return false if Dude::Sentence::FILTERS.key?(word)

        Commands::COMMANDS.key?(word) ||
          Dude::Helpers::Cli.all_commands.key?(word) ||
          Dude::Helpers::Cli.map.key?(word)
      end
    end
  end
end
