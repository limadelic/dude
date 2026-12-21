require_relative 'table'

module Dude
  module Commands
    COMMANDS = Table.new(
      'on' => 'helpers/on_command', 'off' => 'helpers/off_command',
      'sort' => 'helpers/sort_command', 'eli' => 'helpers/eli_command',
      '-rm' => 'helpers/restore_command', 'rm' => 'helpers/rm_command',
      'color' => 'helpers/color_command', 'mv' => 'helpers/move_command',
      'new' => 'helpers/new_command', 'list' => 'helpers/show_command',
      'message' => 'helpers/message_command',
      'role' => 'helpers/role_command', 'gig' => 'helpers/gig_command',
      'todo' => 'helpers/todo_command'
    )
    LIST = 'list'
    MESSAGE = 'message'
  end
end
