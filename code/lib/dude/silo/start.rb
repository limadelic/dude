require 'json'
require_relative 'claude'

module Dude
  module Silo
    class Start
      Failed = Claude::Failed

      PROMPT = 'Say your name and your job in one line.'
      SETTINGS = '{"env":{"CLAUDE_CODE_ADDITIONAL_DIRECTORIES_CLAUDE_MD":"1"}}'

      def initialize(name, folder, home)
        @name = name
        @folder = folder
        @home = home
      end

      def call
        session(job(Claude.run(*command, chdir: @folder)))
      end

      private

      def job(out)
        out[/backgrounded\W+(\h+)/, 1]
      end

      def command
        [
          '--bg', '--name', @name, '--add-dir', @home,
          '--settings', SETTINGS,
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
