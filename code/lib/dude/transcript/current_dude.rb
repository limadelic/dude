module Dude
  module Transcript
    def self.current_dude(...) = CurrentDude.new(...)

    class CurrentDude
      def initialize(registry)
        @registry = registry
      end

      def call(session_name: nil, customTitle: nil, agentName: nil)
        [session_name, customTitle, agentName].reduce(nil) do |result, name|
          result || (@registry.dude_id(name) if name && !name.empty?)
        end
      end
    end
  end
end
