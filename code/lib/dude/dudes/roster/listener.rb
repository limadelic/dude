require_relative 'quiet'

module Dude
  module Dudes
    class Roster
      class Listener
        @heard = {}

        def self.hear(**events)
          @heard.merge!(events)
        end

        def self.for(event)
          @heard.fetch(event, Quiet)
        end
      end
    end
  end
end
