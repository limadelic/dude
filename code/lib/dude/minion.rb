require 'json'
require_relative 'terminal'
require_relative 'minion/desk'
require_relative 'minion/rule'

module Dude
  class Minion
    def initialize(name, input = Terminal, rule = Rule.new(Desk.new(name)))
      @input = input
      @rule = rule
    end

    def run
      data = call_data
      answer(data, call_reason(data))
    rescue StandardError
      nil
    end

    private

    def answer(data, reason)
      return unless reason

      Terminal.puts JSON.generate(output(data, reason))
      Terminal.flush
    end

    def call_data
      JSON.parse(@input.read)
    rescue StandardError
      nil
    end

    def call_reason(data)
      @rule.reason(data) if data
    rescue StandardError
      nil
    end

    def output(data, reason)
      return ask(reason) if data['hook_event_name'] == 'PermissionRequest'

      deny(reason)
    end

    def ask(reason)
      {
        hookSpecificOutput: {
          hookEventName: 'PermissionRequest',
          decision: { behavior: 'deny', message: reason }
        }
      }
    end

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
