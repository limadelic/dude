require_relative 'watcher'

module Dude
  class Minion
    module Bash
      class HardKill
        Watcher = Bash::Watcher
        TRAP = Watcher::TRAP
        DEFAULT = 120_000
        MAX = 600_000
        LONG = /
          \bgit\b[^;&|]*\s(commit|push)\b |
          \b(gem|bundle|brew|npm|rake|make)\ install\b
        /x

        def initialize(data, left)
          @data = data
          @left = left
        end

        def input
          tool_input.merge(changes) if applies?
        end

        private

        def applies?
          @data['hook_event_name'] == 'PreToolUse' &&
            @data['permission_mode'] == 'bypassPermissions' &&
            @data['tool_name'] == 'Bash' && !command.start_with?(TRAP)
        end

        def tool_input = @data['tool_input']

        def command = tool_input['command']

        def changes
          { 'command' => Watcher.wrap(command, seconds) }.merge(grant)
        end

        def grant
          return {} unless long? && @left

          { 'timeout' => [@left * 1000, MAX].min.floor }
        end

        def long? = command.match?(LONG)

        def seconds = [[budget, @left].compact.min.floor - 1, 1].max

        def budget
          limit = MAX / 1000.0
          return [@left, limit].min if long? && @left

          [(tool_input['timeout'] || DEFAULT).to_f / 1000, limit].min
        end
      end
    end
  end
end
