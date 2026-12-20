require 'open3'

module Dude
  module Silo
    class Claude
      class Failed < StandardError
      end

      UNSET = { 'ANTHROPIC_MODEL' => nil, 'CLAUDE_CODE_SUBAGENT_MODEL' => nil }

      def self.run(*arguments, chdir: '.')
        out, status = Open3.capture2e(UNSET, 'claude', *arguments, chdir: chdir)
        out.force_encoding(Encoding::UTF_8)
        status.success? ? out : raise(Failed, last_line(out))
      end

      def self.last_line(out)
        out.lines.last.to_s.strip
      end

      private_class_method :last_line
    end
  end
end
