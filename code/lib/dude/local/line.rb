require_relative 'asks'
require_relative 'block'
require_relative 'merge'
require_relative 'warnings'
require_relative '../status_line/status_file'

module Dude
  module Local
    class Line
      COMPACT = 'compact'
      PROMPT = 'UserPromptSubmit'
      NEW_CONTEXT = %w[startup clear compact]

      def initialize(input, claude)
        @input = input
        @claude = claude
        @block = Block.new(input, claude)
        @warnings = Warnings.new(input, claude)
      end

      def call
        return prompt if @input['hook_event_name'] == PROMPT

        forget_base if NEW_CONTEXT.include?(@input['source'])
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

      def forget_base
        status = Dude::StatusLine::StatusFile.load(Dir.pwd)
        return unless status.key?('base')

        Dude::StatusLine::StatusFile.save(Dir.pwd, status.except('base'))
      end

      def compact
        @merge = Merge.new(@input['transcript_path'])
        [
          @block.call(fix: true, merge: @merge), *@warnings.call,
          @block.own_text, Asks.new(@input, @claude, @merge).call
        ].compact.reject(&:empty?).join("\n")
      end
    end
  end
end
