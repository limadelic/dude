require_relative '../claude'
require_relative 'run/row'
require_relative '../../loops/agents'

module Dude
  module Dudes
    module Sleep
      class Stop
        def initialize(name, session)
          @name = name
          @session = session
        end

        def call
          row = live
          return unless row
          raise Claude::Named, "#{@name} has no session" unless row['id']

          yield if block_given?
          Claude.run('stop', row['id'])
        end

        private

        def live
          Run::Row.find(Loops::Agents.new.rows, @session, @name)
        end
      end
    end
  end
end
