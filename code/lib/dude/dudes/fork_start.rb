require_relative 'start'
require_relative 'resume_flags'

module Dude
  module Dudes
    class ForkStart < Start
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
        "You are #{@name} now, a fork of #{@parent.name}. " \
          "The open work stays with #{@parent.name}. " \
          'Say your name and your job in one line.'
      end
    end
  end
end
