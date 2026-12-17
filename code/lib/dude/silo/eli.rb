require 'open3'

module Dude
  module Silo
    class Eli
      OK = 'ok eli'
      NOT_FOUND = 'bad eli: not found'

      def self.rules
        out, err, status = Open3.capture3('eli', '--rules', 'local')
        return out if status.exitstatus.zero?

        bad(status.exitstatus, err)
      rescue Errno::ENOENT
        NOT_FOUND
      end

      def self.bad(code, err)
        "bad eli: exit #{code}: #{err.strip}"
      end

      def initialize(path)
        @path = path
      end

      def call
        out, err, status = Open3.capture3('eli', '--profile', 'local', @path)
        verdict(status.exitstatus, out, err)
      rescue Errno::ENOENT
        NOT_FOUND
      end

      private

      def verdict(code, out, err)
        return OK if code.zero?
        return out if code == 1

        self.class.bad(code, err)
      end
    end
  end
end
