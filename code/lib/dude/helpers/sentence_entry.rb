require_relative '../sentence'
require_relative '../switch_name'
require_relative '../book/index'
require_relative 'sentence_command'
require_relative 'usage'

module Dude
  module Helpers
    module SentenceEntry
      include Usage

      def start(args = ARGV, config = {})
        return puts(Dude::Book::Index.call) if args == %w[book index]

        registry = Dude::Helpers.registry
        args = Dude::SwitchName.rewrite(args, registry, commands.keys, typed)
        return super unless Dude::Sentence.starts?(args)

        SentenceCommand.new(args, Dude::Helpers.registry).call
      end

      def typed = all_commands.keys + map.keys

      def handle_no_command_error(*)
        usage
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
