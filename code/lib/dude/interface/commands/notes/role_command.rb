require_relative 'line_command'

module Dude
  module Interface
    module Commands
      module Notes
        class RoleCommand < LineCommand
          def key = 'role'
          def kinds = %w[idol core]
        end
      end
    end
  end
end
