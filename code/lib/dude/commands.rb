require_relative 'table'
require_relative 'local/body'

module Dude
  def self.commands = Commands

  module Commands
    Body = Local::Body

    def self.commands = COMMANDS
    def self.list = LIST
    def self.message = MESSAGE

    SECTION = 'helpers/notes/section_command'
    BUILT_IN = {
      'on' => 'helpers/power/on_command',
      'off' => 'helpers/power/off_command',
      'sort' => 'helpers/acts/sort_command',
      'eli' => 'helpers/notes/eli/command',
      '-rm' => 'helpers/power/restore_command',
      'rm' => 'helpers/power/rm_command',
      'color' => 'helpers/acts/color_command',
      'mv' => 'helpers/acts/move_command',
      'timeout' => 'helpers/acts/timeout_command',
      'new' => 'helpers/new_command', 'list' => 'helpers/views/show_command',
      'message' => 'helpers/acts/message_command',
      'role' => 'helpers/notes/role_command',
      'gig' => 'helpers/notes/gig_command',
      'plan' => 'helpers/notes/plan_command',
      'cat' => 'helpers/notes/cat_command',
      'minion' => 'helpers/entry/minion_sentence'
    }

    def self.paths(words)
      BUILT_IN.merge(words.to_h { [_1, SECTION] }) { |_, built, _| built }
    end

    COMMANDS = Table.new(paths(Body.words), ['minion'])
    LIST = 'list'
    MESSAGE = 'message'
  end
end
