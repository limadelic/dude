module Dude
  module Guide
    module Pour
      private

      def pour(run, io, out)
        return unless copy(run, io, out)

        mark = end_mark(run, io)
        close(run)
        out << mark
      end

      def close(run)
        return unless @run.equal?(run)

        @ending = true
        run.stop
        @run = nil
        @gate.unlock if @gate.owned?
      end

      def end_mark(run, io)
        watch = Thread.new { leave(run, io) }
        "\e]777;exit=#{run.code}\a"
      ensure
        watch&.kill
      end

      def leave(run, io)
        loop do
          IO.select([io])
          return run.stop if gone?(io)
        end
      end

      def copy(run, io, out)
        while here?(run, io)
          text = run.read or return true
          out << text
        end
      end

      def here?(run, io)
        loop do
          ready, = IO.select([run.screen, io])
          return false if ready.include?(io) && gone?(io)
          return true if ready.include?(run.screen)
        end
      end

      def gone?(io)
        io.read_nonblock(1024, exception: false).nil?
      rescue Errno::ECONNRESET
        true
      end
    end
  end
end
