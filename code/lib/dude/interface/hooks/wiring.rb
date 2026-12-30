module Dude
  module Interface
    class Hooks
      module Wiring
        Hook = Struct.new(:event, :matcher, :word, :needs) do
          def ours?(entry)
            bin, *words = entry['command'].to_s.split
            File.basename(bin.to_s) == 'dude' && words == word.split
          end

          def reaches?(group) = needs.nil? || covers?(group)

          def covers?(group)
            return group['matcher'].nil? unless needs

            words = group['matcher'].to_s.split('|')
            words.empty? || words.include?('*') || (needs - words).empty?
          end
        end
        OLD_MINION = Hook.new(
          'PreToolUse', 'Bash|Edit|Write', 'minion dude'
        )
        RECAP = Hook.new('PreCompact', nil, 'recap', nil)
        HOOKS = [
          Hook.new('PreToolUse', nil, 'minion', %w[*]),
          Hook.new('PermissionRequest', nil, 'minion', nil),
          RECAP,
          Hook.new('SessionStart', 'compact', 'recap', %w[compact]),
          Hook.new('SessionStart', 'clear', 'recap', %w[clear]),
          Hook.new('UserPromptSubmit', nil, 'recap', nil)
        ]
      end
    end
  end
end
