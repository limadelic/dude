module Dude
  module Interface
    class Bar
      class Entry
        WORDS = %w[bar status_line].freeze

        def initialize(command, line)
          @command = command
          @line = line
        end

        def gone? = !@line

        def ours?
          return false unless text.is_a?(String)

          bin, word = text.split.last(2)
          WORDS.include?(word) && File.basename(bin.to_s) == 'dude'
        end

        def other? = !gone? && !ours?

        def aimed? = text == @command

        def aim
          return @line.merge('command' => @command) if @line

          { 'type' => 'command', 'command' => @command, 'padding' => 0 }
        end

        private

        def text = (@line['command'] if @line.is_a?(Hash))
      end
    end
  end
end
