require 'json'
require_relative '../child'

module Dude
  class Uninstall
    module Live
      def self.rows
        out, _err, status = Dude::Child.capture3(
          'claude', 'agents', '--all', '--json'
        )
        rows = JSON.parse(out) if status.success?
        rows if rows.is_a?(Array)
      rescue Errno::ENOENT, JSON::ParserError
        nil
      end
    end
  end
end
