require_relative 'section'

module Dude
  module Local
    class Riley
      HEADING = 'Riley'
      LEVEL = '##'
      ROW = '- riley:'

      def initialize(path)
        @path = path
      end

      def line
        return unless @path

        riley_row(File.read(@path).lines)
      rescue SystemCallError
        nil
      end

      private

      def riley_row(lines)
        rows = lines[Section.new(lines, HEADING, LEVEL).body]
        rows.find { |row| row.start_with?(ROW) }&.rstrip
      end
    end
  end
end
