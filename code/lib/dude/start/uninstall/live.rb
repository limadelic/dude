require_relative '../../files'
require_relative '../../shell'

module Dude
  module Start
    class Uninstall
      module Live
        def self.rows
          out, _err, status = Shell.capture3(
            'claude', 'agents', '--all', '--json'
          )
          rows = Files.data(out) if status&.success?
          rows if rows.is_a?(Array)
        end
      end
    end
  end
end
