require_relative 'claude/failed'
require_relative 'claude/busy'
require_relative 'claude/missing'
require_relative 'claude/ask'
require_relative 'claude/call'
require_relative '../launch/child'

module Dude
  module Dudes
    class Claude
      UNSET = { 'ANTHROPIC_MODEL' => nil, 'CLAUDE_CODE_SUBAGENT_MODEL' => nil }

      def self.run(...) = Call.new.run(...)

      def self.start(*arguments, chdir: '.')
        run(*arguments, chdir: chdir)
      rescue Failed => e
        raise unless refused?(e) && Ask.terminal?

        Ask.new(arguments, chdir, e.message).call
      end

      def self.refused?(error) = error.all.include?('not trusted')

      def self.no_state(job) = "no state for job #{job}"
    end
  end
end
