require_relative 'local'

module Dude
  class Compact
    class Riley
      LINE = /\A(-\s*)?Riley:/i

      def initialize(name, cwd)
        @name = name
        @cwd = cwd
      end

      def line
        path = Local.new(@name, @cwd).path
        return unless path

        File.read(path).split("\n").find { |text| text.match?(LINE) }&.strip
      end
    end
  end
end
