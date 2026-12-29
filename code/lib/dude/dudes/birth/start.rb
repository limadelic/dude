require 'json'
require 'shellwords'
require_relative '../claude'
require_relative '../sleep/run/id'
require_relative '../../env'
require_relative '../../files'

module Dude
  module Dudes
    module Birth
      def self.files = Start.files
      def self.skip = Start.skip
      def self.start = Start

      class Start
        Id = Sleep::Run::Id

        def self.failed = Failed
        def self.files = FILES
        def self.skip = SKIP

        Failed = Claude.failed

        PROMPT = 'Say your name and your job in one line.'
        SKIP = '--dangerously-skip-permissions'
        FILES = %w[CLAUDE.md CLAUDE.local.md].freeze

        def initialize(name, folder, home)
          @name = name
          @folder = folder
          @home = home
        end

        def call
          session(Id.launch(*command, chdir: @folder))
        end

        private

        def command
          ['--bg', '--name', @name, *self.class.flags(@home), PROMPT]
        end

        def self.flags(home, files = FILES)
          ['--settings', settings(home, files), SKIP]
        end

        def self.settings(home, files = FILES)
          hooks = files.map { |file| hook(File.join(home, file)) }
          JSON.generate('hooks' => { 'SessionStart' => [{ 'hooks' => hooks }] })
        end

        def self.hook(path)
          command = Shellwords.join([Env.bin, 'home_file', path])
          { 'type' => 'command', 'command' => command }
        end

        def session(job)
          stored = Files.json(state(job))
          raise Failed, Claude.no_state unless stored

          stored['sessionId']
        end

        def state(job)
          File.join(Env.claude, 'jobs', job, 'state.json')
        end
      end
    end
  end
end
