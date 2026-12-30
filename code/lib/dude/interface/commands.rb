require_relative '../table'
require_relative '../local/body'

module Dude
  module Interface
    module Commands
      Body = Local::Body

      SECTION = 'helpers/notes/section_command'
      BUILT_IN = {
        'on' => 'interface/commands/power/on_command',
        'off' => 'interface/commands/power/off_command',
        'sort' => 'helpers/acts/sort_command',
        'eli' => 'helpers/notes/eli/command',
        '-rm' => 'interface/commands/power/restore_command',
        'rm' => 'interface/commands/power/rm_command',
        'color' => 'helpers/acts/color_command',
        'mv' => 'helpers/acts/move_command',
        'timeout' => 'helpers/acts/timeout_command',
        'new' => 'helpers/new_command',
        'list' => 'interface/commands/views/show_command',
        'message' => 'helpers/acts/message_command',
        'role' => 'helpers/notes/role_command',
        'gig' => 'helpers/notes/gig_command',
        'plan' => 'helpers/notes/plan_command',
        'cat' => 'helpers/notes/cat_command',
        'minion' => 'interface/grammar/entry/minion_sentence'
      }

      def self.paths(words)
        BUILT_IN.merge(words.to_h { [_1, SECTION] }) { |_, built, _| built }
      end

      COMMANDS = Table.new(paths(Body.words), ['minion'])
      LIST = 'list'
      MESSAGE = 'message'
    end
  end
end
