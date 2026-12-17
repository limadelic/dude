require 'open3'

module Dude
  module Silo
    class Eli
      def initialize(path)
        @path = path
      end

      def call
        out, err, status = Open3.capture3('eli', '--profile', 'local', @path)
        verdict(status.exitstatus, out, err)
      rescue Errno::ENOENT
        'bad eli: not found'
      end

      private

      def verdict(code, out, err)
        return 'ok eli' if code.zero?
        return out if code == 1

        "bad eli: exit #{code}: #{err.strip}"
      end
    end
  end
end
