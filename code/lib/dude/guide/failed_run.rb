module Dude
  module Guide
    class FailedRun
      attr_reader :screen, :code

      def initialize(text, code = 1)
        @screen, pen = IO.pipe
        pen.write(text.gsub("\n", "\r\n"))
        pen.close
        @code = code
      end

      def read = @screen.gets

      def id = nil

      def stop = @screen.close
    end
  end
end
