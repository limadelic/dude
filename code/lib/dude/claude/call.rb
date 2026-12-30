require_relative 'failure/failed'
require_relative 'failure/missing'
require_relative '../files'
require_relative '../shell'

module Dude
  module Claude
    class Call
      Failed = Failure::Failed
      Missing = Failure::Missing
      UNSET = {
        'ANTHROPIC_MODEL' => nil, 'CLAUDE_CODE_SUBAGENT_MODEL' => nil
      }.freeze

      def run(*arguments, chdir: '.')
        check(chdir)
        out, err, status = Shell.capture3(
          UNSET, 'claude', *arguments, chdir: chdir
        )
        raise Missing unless status

        result(out, err, status)
      end

      private

      def check(chdir)
        return if chdir.nil? || Files.directory?(chdir)

        raise Failed, "no folder #{chdir}"
      end

      def result(out, err, status)
        out.force_encoding('UTF-8')
        return out if status.success?

        err.force_encoding('UTF-8')
        raise Failed.new(last(err.empty? ? out : err), all: out + err)
      end

      def last(text)
        text.lines.map(&:strip).reject(&:empty?).last.to_s
      end
    end
  end
end
