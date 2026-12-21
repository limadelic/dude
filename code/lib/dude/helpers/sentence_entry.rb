require_relative '../sentence'
require_relative 'sentence_command'
require_relative 'usage'

module Dude
  module Helpers
    module SentenceEntry
      def start(args = ARGV, config = {})
        return super unless Dude::Sentence.starts?(args)

        SentenceCommand.new(args, Dude::Helpers.registry).call
      end

      def handle_no_command_error(*)
        warn Usage::TEXT
        exit 1
      end

      def help(shell, subcommand = false)
        super
        shell.say "Sentence: dude FILTERS [COMMAND]"
        shell.say "Sentence filters: #{Dude::Sentence.filter_words}"
        shell.say "Sentence commands: #{Dude::Sentence.command_words}"
      end
    end
  end
end
