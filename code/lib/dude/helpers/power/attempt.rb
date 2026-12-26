require_relative '../../dudes/claude'

module Dude
  module Helpers
    module Power
      module Attempt
        def self.call(name)
          yield
          true
        rescue Dude::Dudes::Claude::Failed => e
          puts "failed: #{name}: #{e.message}"
          false
        end

        def self.found(name, found)
          found ? true : no_session(name)
        end

        def self.line(name) = "failed: no session: #{name}"

        def self.no_session(name)
          puts line(name)
          false
        end
      end
    end
  end
end
