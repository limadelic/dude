require_relative '../../terminal'
require_relative '../../dudes/claude'

module Dude
  module Helpers
    def self.attempt(...) = Power.attempt(...)

    module Power
      def self.attempt = Attempt

      module Attempt
        def self.call(name)
          yield
          true
        rescue Dude::Dudes::Claude::Failed => e
          Terminal.puts message(name, e)
          false
        end

        def self.message(name, error)
          return error.message if error.is_a?(Dude::Dudes::Claude::Named)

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
