require_relative 'table'
require_relative 'local/body'

module Dude
  module Commands
    SECTION = 'helpers/notes/section_command'
    COMMANDS = Table.new(
      {
        'on' => 'helpers/on_command', 'off' => 'helpers/off_command',
        'sort' => 'helpers/sort_command', 'eli' => 'helpers/notes/eli_command',
        '-rm' => 'helpers/restore_command', 'rm' => 'helpers/rm_command',
        'color' => 'helpers/color_command', 'mv' => 'helpers/move_command',
        'new' => 'helpers/new_command', 'list' => 'helpers/show_command',
        'message' => 'helpers/message_command',
        'role' => 'helpers/notes/role_command',
        'gig' => 'helpers/notes/gig_command',
        'plan' => 'helpers/notes/plan_command',
        'cat' => 'helpers/notes/cat_command',
        'minion' => 'helpers/minion_sentence',
        **Local::Body::HEADINGS.keys.to_h { |word| [word, SECTION] }
      },
      ['minion']
    )
    LIST = 'list'
    MESSAGE = 'message'
  end
end
