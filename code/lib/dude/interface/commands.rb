require_relative 'table'
require_relative '../local/body'

module Dude
  module Interface
    module Commands
      Body = Local::Body

      SECTION = 'interface/commands/notes/section_command'
      BUILT_IN = {
        'on' => 'interface/commands/power/on_command',
        'off' => 'interface/commands/power/off_command',
        'sort' => 'interface/commands/acts/sort_command',
        'eli' => 'interface/commands/notes/eli/command',
        '-rm' => 'interface/commands/power/restore_command',
        'rm' => 'interface/commands/power/rm_command',
        'color' => 'interface/commands/acts/color_command',
        'mv' => 'interface/commands/acts/move_command',
        'timeout' => 'interface/commands/acts/timeout_command',
        'new' => 'interface/commands/new_command',
        'list' => 'interface/commands/views/show_command',
        'message' => 'interface/commands/acts/message_command',
        'role' => 'interface/commands/notes/role_command',
        'gig' => 'interface/commands/notes/gig_command',
        'plan' => 'interface/commands/notes/plan_command',
        'cat' => 'interface/commands/notes/cat_command',
        'migos' => 'interface/commands/acts/migos_command',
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
