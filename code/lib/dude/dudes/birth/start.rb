require 'json'
require 'shellwords'
require_relative '../claude'
require_relative '../sleep/run/id'
require_relative '../../bin'
require_relative '../../json_file'

module Dude
  module Dudes
    module Birth
      class Start
        Failed = Claude::Failed

        PROMPT = 'Say your name and your job in one line.'
        SKIP = '--dangerously-skip-permissions'
        FILES = %w[CLAUDE.md CLAUDE.local.md].freeze

        def initialize(name, folder, home)
          @name = name
          @folder = folder
          @home = home
        end

        def call
          session(Sleep::Run::Id.launch(*command, chdir: @folder))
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
          command = Shellwords.join([Bin.path, 'home_file', path])
          { 'type' => 'command', 'command' => command }
        end

        def session(job)
          stored = JsonFile.new(state(job)).read
          raise Failed, Claude.no_state(job) unless stored

          stored['sessionId']
        end

        def state(job)
          File.join(Dir.home, '.claude', 'jobs', job, 'state.json')
        end
      end
    end
  end
end
