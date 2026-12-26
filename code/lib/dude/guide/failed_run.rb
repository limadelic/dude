module Dude
  module Guide
    class FailedRun
      attr_reader :screen

      def initialize(text)
        @screen, pen = IO.pipe
        pen.write(text.gsub("\n", "\r\n"))
        pen.close
      end

      def read = @screen.gets

      def code = 1

      def stop = @screen.close
    end
  end
end
