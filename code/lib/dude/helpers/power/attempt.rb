require_relative '../../terminal'
require_relative '../../claude/cli'

module Dude
  module Helpers
    module Power
      module Attempt
        Failed = Claude::Failure::Failed
        Named = Claude::Failure::Named

        def self.call(name)
          yield
          true
        rescue Failed => e
          Terminal.puts message(name, e)
          false
        end

        def self.message(name, error)
          return error.message if error.is_a?(Named)

          "#{name}: #{error.message}"
        end

        def self.found(name, found)
          found ? true : no_session(name)
        end

        def self.line(name) = "#{name} has no session"

        def self.no_session(name)
          Terminal.puts line(name)
          false
        end
      end
    end
  end
end
