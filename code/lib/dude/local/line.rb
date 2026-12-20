require_relative 'asks'
require_relative 'block'
require_relative 'merge'
require_relative 'warnings'
require_relative '../status_line/context_base_cache'

module Dude
  module Local
    class Line
      COMPACT = 'compact'
      PROMPT = 'UserPromptSubmit'

      def initialize(input, claude)
        @input = input
        @claude = claude
        @block = Block.new(input, claude)
        @warnings = Warnings.new(input, claude)
      end

      def call
        return prompt if @input['hook_event_name'] == PROMPT
        return compact if @input['source'] == COMPACT

        [@block.call, *@warnings.call, @block.own_text]
          .compact.join("\n")
      end

      def mark
        @merge&.mark
      end

      private

      def prompt
        "Your local: #{@block.path}" if @block.path
      end

      def compact
        Dude::StatusLine::ContextBaseCache.new.clear(@input['session_id'])
        @merge = Merge.new(@input['transcript_path'])
        [
          @block.call(fix: true, merge: @merge), *@warnings.call,
          @block.own_text, Asks.new(@input, @claude, @merge).call
        ].compact.reject(&:empty?).join("\n")
      end
    end
  end
end
