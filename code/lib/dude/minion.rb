require 'json'
require_relative 'local/session'

module Dude
  class Minion
    TOOLS = %w[Bash Edit Write].freeze
    DENY = {
      hookSpecificOutput: {
        hookEventName: 'PreToolUse',
        permissionDecision: 'deny',
        permissionDecisionReason: 'send the minion'
      }
    }.freeze

    def initialize(name, home = Dude::Local::Session.home)
      @name = name
      @home = home
    end

    def run
      puts JSON.generate(DENY) if deny?
    rescue StandardError
      nil
    end

    private

    def deny?
      @name && data_deny?(JSON.parse(input))
    end

    def input
      return '' unless IO.select([$stdin], nil, nil, 1)

      $stdin.read
    end

    def data_deny?(data)
      data.is_a?(Hash) && main?(data) && owner(data['session_id']) == @name
    end

    def main?(data)
      TOOLS.include?(data['tool_name']) && !data.key?('agent_id')
    end

    def owner(id) = Dude::Local::Session.new(id, @home).name
  end
end
