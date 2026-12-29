require_relative '../key/section'
require_relative '../text'

module Dude
  module Local
    module Recap
      class Riley
        Section = Key::Section

        HEADING = 'Riley'
        LEVEL = '##'
        ROW = '- riley:'

        def initialize(path)
          @path = path
        end

        def line
          return unless @path

          riley_row(Text.read(@path).lines)
        end

        private

        def riley_row(lines)
          rows = lines[Section.new(lines, HEADING, LEVEL).body]
          rows.find { |row| row.start_with?(ROW) }&.rstrip
        end
      end
    end
  end
end
