require 'open3'
require 'timeout'
require 'tmpdir'

module Dude
  class Compact
    class Clean
      COMMAND = [
        'env', '-u', 'ANTHROPIC_MODEL', '-u', 'CLAUDE_CODE_SUBAGENT_MODEL',
        'claude', '-p', '--model', 'haiku', '--tools', ''
      ]
      PROMPT = "Clean these messages. Remove swearing and useless asks " \
               "(insults with no content, 'wake up', a bare '?'). " \
               "Fix speech-to-text spelling. Keep each message's meaning " \
               "and its timestamp. Output only the cleaned lines."
      TIMEOUT = 120
      NEWLINE = "\n"

      def initialize(lines)
        @lines = lines
      end

      def call
        return @lines if @lines.empty?

        cleaned.empty? ? @lines : cleaned
      rescue Timeout::Error, SystemCallError
        @lines
      end

      private

      def cleaned
        out, status = Timeout.timeout(TIMEOUT) { run }
        return [] unless status.success?

        out.lines.map(&:strip).reject(&:empty?)
      end

      def run
        Open3.capture2(*COMMAND, stdin_data: input, chdir: Dir.tmpdir)
      end

      def input
        [PROMPT, *@lines].join(NEWLINE)
      end
    end
  end
end
