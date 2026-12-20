require 'json'
require 'open3'

module Dude
  module Silo
    class Start
      class Failed < StandardError
      end

      PROMPT = 'Say your name and your job in one line.'
      UNSET = { 'ANTHROPIC_MODEL' => nil, 'CLAUDE_CODE_SUBAGENT_MODEL' => nil }

      def initialize(name, folder, home)
        @name = name
        @folder = folder
        @home = home
      end

      def call
        out, status = Open3.capture2e(UNSET, *command, chdir: @folder)
        out.force_encoding(Encoding::UTF_8)
        status.success? ? session(job(out)) : raise(Failed, last_line(out))
      end

      private

      def job(out)
        out[/backgrounded\W+(\h+)/, 1]
      end

      def last_line(out)
        out.lines.last.to_s.strip
      end

      def command
        [
          'claude', '--bg', '--name', @name, '--add-dir', @home,
          '--dangerously-skip-permissions', PROMPT
        ]
      end

      def session(job)
        path = File.join(Dir.home, '.claude', 'jobs', job, 'state.json')
        JSON.load_file(path)['sessionId']
      end
    end
  end
end
