require 'json'
require 'time'
require_relative '../../files'

module Dude
  module Local
    module Recap
      class Boundary
        MARK = '"subtype":"compact_boundary"'

        def initialize(path)
          @path = path
        end

        def time
          return unless Files.file?(@path)

          Files.foreach(@path).filter_map { |line| at(line) }.last
        end

        private

        def at(line)
          return unless line.include?(MARK)

          row = JSON.parse(line.dup.force_encoding('UTF-8').scrub)
          Time.parse(row['timestamp']) if boundary?(row)
        rescue JSON::ParserError, ArgumentError, TypeError
          nil
        end

        def boundary?(row)
          row['type'] == 'system' && row['subtype'] == 'compact_boundary'
        end
      end
    end
  end
end
