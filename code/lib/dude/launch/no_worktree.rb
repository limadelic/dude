require_relative '../files'
require_relative '../terminal'

module Dude
  module Launch
    def self.no_worktree(...) = NoWorktree.new(...)

    class NoWorktree
      REASON = 'Worktrees are not allowed. Run the agent without isolation, ' \
        'in the dom folder on its branch.'.freeze

      def run
        return unless worktree?

        Terminal.warn REASON
        Terminal.exit 2
      end

      private

      def worktree?
        input = Files.data(Terminal.input.read) || {}
        input.dig('tool_input', 'isolation') == 'worktree'
      rescue TypeError, NoMethodError
        false
      end
    end
  end
end
