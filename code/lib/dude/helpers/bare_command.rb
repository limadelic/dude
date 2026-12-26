require_relative '../sentence'
require_relative '../commands'
require_relative '../bar'
require_relative '../global'

module Dude
  module Helpers
    class BareCommand
      SENT = %w[
        abide abided ask tell reply sub unpub tcr transcript
        background_tasks hooks recap
      ].freeze
      SECTIONS = Local::Body::HEADINGS.keys.freeze
      WORDS = {
        'bar' => ->(tail) { tail.all? { Dude::Bar::WORDS.include?(_1) } },
        'local' => ->(tail) { tail.size == 1 && SECTIONS.include?(tail[0]) },
        'global' => ->(tail) { tail.size == 1 && Dude::Global.new.section?(tail) }
      }.freeze

      def initialize(sentence)
        @sentence = sentence
      end

      def refused?
        @sentence.command == Commands::MESSAGE &&
          @sentence.filters.any? && command_word?(word) && nameless?
      end

      def word = @sentence.words.first

      private

      def nameless?
        tail = @sentence.words.drop(1)
        return true if tail.empty?
        return WORDS[command].call(tail) if WORDS.key?(command)

        fits?(tail)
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
