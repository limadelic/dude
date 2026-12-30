require_relative 'nobody'

module Dude
  module Dudes
    class Roster
      class Listener
        @heard = {}

        def self.hear(**events)
          @heard.merge!(events)
        end

        def self.for(event)
          @heard.fetch(event, Nobody)
        end
      end
    end
  end
end
