require_relative '../sentence'
require_relative '../dom/unknown'
require_relative '../table'
require_relative 'doms_command'
require_relative 'usage'

module Dude
  module Helpers
    class SentenceCommand
      include Usage

      ACTIONS = Dude::Table.new(
        'list' => 'helpers/show_command', 'off' => 'helpers/off_command',
        'rm' => 'helpers/rm_command', '-rm' => 'helpers/restore_command',
        'sort' => 'helpers/sort_command', 'eli' => 'helpers/eli_command',
        'new' => 'helpers/new_command', 'mv' => 'helpers/move_command',
        'color' => 'helpers/color_command', 'on' => 'helpers/on_command',
        'message' => 'helpers/message_command'
      )

      def initialize(words, registry)
        @words = words
        @registry = registry
        @sentence = Dude::Sentence.new(words)
      end

      def call
        return DomsCommand.new(@words, @registry).call if doms?
        return usage unless ACTIONS.key?(@sentence.command)

        ACTIONS[@sentence.command].new(@words, @registry).call
      rescue Dude::Dom::Unknown => e
        abort e.message
      end

      private

      def doms?
        @sentence.terms.any? { |term| term.kind == 'doms' }
      end
    end
  end
end
