require_relative '../files'
require_relative '../local/text'

module Dude
  module Dom
    def self.don(...) = Don.new(...)

    class Don
      ROW = %r{^\|\s*@(\S+)\s*\|\s*don\s*\|}
      HEADER = /^Don:\s*@(\S+)/

      def initialize(label)
        @label = label
      end

      def name
        file = "#{@label}/CLAUDE.md"
        return unless Files.exist?(file)

        text = Local::Text.read(file)
        text[ROW, 1] || text[HEADER, 1]
      end
    end
  end
end
