module Dude
  module Guide
    class Opener
      def initialize(command = default)
        @command = command
      end

      def call(url)
        pid = Process.spawn(@command, url, out: File::NULL, err: File::NULL)
        Process.detach(pid)
      rescue SystemCallError
        nil
      end

      private

      def default = mac? ? 'open' : 'xdg-open'

      def mac? = RbConfig::CONFIG['host_os'].match?(/darwin/)
    end
  end
end
