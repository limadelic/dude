require_relative '../sentence'
require_relative 'sentence_command'

module Dude
  module Helpers
    module SentenceEntry
      def start(args = ARGV, config = {})
        return super unless Dude::Sentence.starts?(args)

        SentenceCommand.new(args, Dude::Helpers.registry).call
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
