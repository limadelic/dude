require_relative '../sentence'
require_relative '../section_name'
require_relative '../switch_name'
require_relative 'sentence_command'
require_relative 'usage'

module Dude
  module Helpers
    module SentenceEntry
      include Usage

      def start(args = ARGV, config = {})
        registry = Dude::Helpers.registry
        args = rewrite(args, registry)
        return super unless Dude::Sentence.starts?(args)

        SentenceCommand.new(args, Dude::Helpers.registry).call
      end

      def rewrite(args, registry)
        Dude::SectionName.new(args, registry).call ||
          Dude::SwitchName.rewrite(
            args, registry, commands.keys, typed, switches
          )
      end

      def typed = all_commands.keys + map.keys

      def switches
        all_commands.select { |_, cmd| cmd.usage.match?(/\b(on|off)\b/) }.keys
      end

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
