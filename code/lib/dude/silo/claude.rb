require 'open3'
require_relative 'claude/failed'
require_relative 'claude/missing'

module Dude
  module Silo
    class Claude
      UNSET = { 'ANTHROPIC_MODEL' => nil, 'CLAUDE_CODE_SUBAGENT_MODEL' => nil }

      def self.run(*arguments, chdir: '.')
        out, status = Open3.capture2e(UNSET, 'claude', *arguments, chdir: chdir)
        out.force_encoding(Encoding::UTF_8)
        status.success? ? out : raise(Failed, last_line(out))
      rescue Errno::ENOENT
        raise Missing
      end

      def self.last_line(out)
        out.lines.map(&:strip).reject(&:empty?).last.to_s
      end
    end
  end
end
