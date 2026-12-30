require_relative '../start'
require_relative '../../sleep/run/resume_flags'

module Dude
  module Dudes
    module Birth
      module Forks
        class Start < Birth::Start
          ResumeFlags = Sleep::Run::ResumeFlags
          def initialize(name, folder, parent, registry)
            super(name, folder, nil)
            @parent = parent
            @registry = registry
          end

          private

          def command
            [
              '--bg', '--name', @name, '--resume', @parent.id, '--fork-session',
              *ResumeFlags.flags(@name, @registry, @parent.id), prompt
            ]
          end

          def prompt
            "You are #{@name} now, a fork of #{@parent.name}. The open " \
              "work stays with #{@parent.name}, and so do its running " \
              'tasks, minions and loops: never start them again, also when a ' \
              'notice says that they did not finish. Say your name and your ' \
              'job in one line, then wait for your own work.'
          end
        end
      end
    end
  end
end
