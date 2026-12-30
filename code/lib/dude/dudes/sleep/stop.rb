require_relative '../../claude/cli'
require_relative 'run/row'
require_relative '../../claude/agents'

module Dude
  module Dudes
    module Sleep
      class Stop
        Cli = Claude::Cli
        Agents = Claude::Agents
        Row = Run::Row
        Named = Claude::Failure::Named

        def initialize(name, session)
          @name = name
          @session = session
        end

        def call
          row = live
          return unless row
          raise Named, "#{@name} has no session" unless row['id']

          yield if block_given?
          Cli.run('stop', row['id'])
        end

        private

        def live
          Row.find(Agents.new.rows, @session, @name)
        end
      end
    end
  end
end
