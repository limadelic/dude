require_relative 'line_command'

module Dude
  module Helpers
    class RoleCommand < LineCommand
      KEY = 'role'
      KINDS = %w[idol core]
    end
  end
end
