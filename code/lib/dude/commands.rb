require_relative 'table'
require_relative 'local/body'

module Dude
  module Commands
    SECTION = 'helpers/section_command'
    COMMANDS = Table.new(
      {
        'on' => 'helpers/on_command', 'off' => 'helpers/off_command',
        'sort' => 'helpers/sort_command', 'eli' => 'helpers/eli_command',
        '-rm' => 'helpers/restore_command', 'rm' => 'helpers/rm_command',
        'color' => 'helpers/color_command', 'mv' => 'helpers/move_command',
        'new' => 'helpers/new_command', 'list' => 'helpers/show_command',
        'message' => 'helpers/message_command',
        'role' => 'helpers/role_command', 'gig' => 'helpers/gig_command',
        'plan' => 'helpers/plan_command',
        'cat' => 'helpers/cat_command', 'minion' => 'helpers/minion_sentence',
        **Local::Body::HEADINGS.keys.to_h { |word| [word, SECTION] }
      },
      ['minion']
    )
    LIST = 'list'
    MESSAGE = 'message'
  end
end
