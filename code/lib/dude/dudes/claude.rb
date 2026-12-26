require_relative 'claude/failed'
require_relative 'claude/busy'
require_relative 'claude/missing'
require_relative 'claude/ask'
require_relative '../launch/child'

module Dude
  module Dudes
    class Claude
      UNSET = { 'ANTHROPIC_MODEL' => nil, 'CLAUDE_CODE_SUBAGENT_MODEL' => nil }

      def self.run(*arguments, chdir: '.')
        check_folder(chdir)
        out, err, status = Launch::Child.capture3(
          UNSET, 'claude', *arguments,
          chdir: chdir
        )
        result(out, err, status)
      rescue Errno::ENOENT
        raise Missing
      end

      def self.start(*arguments, chdir: '.')
        run(*arguments, chdir: chdir)
      rescue Failed => e
        raise unless refused?(e) && Ask.terminal?

        Ask.new(arguments, chdir, e.message).call
      end

      def self.refused?(error) = error.all.include?('not trusted')

      def self.no_state(job) = "no state for job #{job}"

      def self.result(out, err, status)
        out.force_encoding(Encoding::UTF_8)
        return out if status.success?

        err.force_encoding(Encoding::UTF_8)
        raise Failed.new(last_line(err.empty? ? out : err), all: out + err)
      end

      def self.check_folder(chdir)
        raise Failed, "no folder #{chdir}" if chdir && !Dir.exist?(chdir)
      end

      def self.last_line(out)
        out.lines.map(&:strip).reject(&:empty?).last.to_s
      end
    end
  end
end
