module Dude
  module Pomo
    class Launcher
      NAME = 'dude pomo timer'.freeze

      def start(&work)
        reader, writer = IO.pipe
        Process.detach(fork { child(writer, &work) })
        writer.close
        reader.read
      end

      private

      def child(writer, &work)
        detach
        work.call(-> { writer.close })
      ensure
        exit!(0)
      end

      def detach
        Process.setsid
        $0 = NAME
        silence
      end

      def silence
        STDIN.reopen(File::NULL)
        STDOUT.reopen(File::NULL, 'w')
        STDERR.reopen(File::NULL, 'w')
      end
    end
  end
end
