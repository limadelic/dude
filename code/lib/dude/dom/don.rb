module Dude
  module Dom
    class Don
      def initialize(label)
        @label = label
      end

      def name
        file = "#{@label}/CLAUDE.md"
        return unless File.exist?(file)

        File.read(file)[%r{^\|\s*@(\S+)\s*\|\s*don\s*\|}, 1]
      rescue SystemCallError
        nil
      end
    end
  end
end
