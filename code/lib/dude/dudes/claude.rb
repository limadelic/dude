require_relative 'claude/failed'
require_relative 'claude/named'
require_relative 'claude/busy'
require_relative 'claude/missing'
require_relative 'claude/ask'
require_relative 'claude/call'
require_relative 'claude/start'
require_relative '../launch/child'

module Dude
  module Dudes
    class Claude
      UNSET = { 'ANTHROPIC_MODEL' => nil, 'CLAUDE_CODE_SUBAGENT_MODEL' => nil }

      def self.run(...) = Call.new.run(...)

      def self.start(...) = Start.new.run(...)

      def self.no_state = 'the session did not start'
    end
  end
end
