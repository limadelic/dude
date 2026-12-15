module Dude
  class Compact
    class Riley
      LINE = /\A(-\s*)?Riley:/i

      def initialize(path)
        @path = path
      end

      def line
        return unless @path

        File.read(@path).split("\n").find { |text| text.match?(LINE) }&.strip
      end
    end
  end
end
