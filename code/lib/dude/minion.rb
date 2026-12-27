require 'json'
require_relative 'display/bar/input'
require_relative 'minion/desk'
require_relative 'minion/rule'

module Dude
  class Minion
    def initialize(
      name, input = Display::Bar::Input.new, rule = Rule.new(Desk.new(name))
    )
      @input = input
      @rule = rule
    end

    def run
      reason = @rule.reason(JSON.parse(@input.read))
      puts JSON.generate(deny(reason)) if reason
    rescue StandardError
      nil
    end

    private

    def deny(reason)
      {
        hookSpecificOutput: {
          hookEventName: 'PreToolUse',
          permissionDecision: 'deny',
          permissionDecisionReason: reason
        }
      }
    end
  end
end
