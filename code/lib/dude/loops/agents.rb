require 'json'
require 'open3'
require_relative '../silo/claude/missing'

module Dude
  module Loops
    class Agents
      def rows(*flags)
        out, _status = Open3.capture2('claude', 'agents', *flags, '--json')
        JSON.parse(out)
      rescue Errno::ENOENT
        raise Silo::Claude::Missing
      end
    end
  end
end
