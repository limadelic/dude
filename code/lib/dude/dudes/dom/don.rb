require_relative '../../files'

module Dude
  module Dudes
    module Dom
      class Don
        ROW = %r{^\|\s*@(\S+)\s*\|\s*don\s*\|}
        HEADER = /^Don:\s*@(\S+)/

        def initialize(label)
          @label = label
        end

        def name
          file = "#{@label}/CLAUDE.md"
          return unless Files.exist?(file)

          text = Files.text(file).to_s.dup.force_encoding('UTF-8').scrub
          text[ROW, 1] || text[HEADER, 1]
        end
      end
    end
  end
end
