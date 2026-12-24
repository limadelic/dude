require_relative '../silo/claude'

module Dude
  module Helpers
    module Attempt
      def self.call(name)
        yield
        true
      rescue Dude::Silo::Claude::Failed => e
        puts "failed: #{name}: #{e.message}"
        false
      end

      def self.session(name, id, &block)
        return no_session(name) unless id

        call(name, &block)
      end

      def self.found(name, found)
        found ? true : no_session(name)
      end

      def self.no_session(name)
        puts "failed: no session: #{name}"
        false
      end
    end
  end
end
