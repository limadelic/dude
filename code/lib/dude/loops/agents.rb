require 'json'
require 'open3'

module Dude
  module Loops
    class Agents
      def rows(*flags)
        out, _status = Open3.capture2('claude', 'agents', *flags, '--json')
        JSON.parse(out)
      end
    end
  end
end
