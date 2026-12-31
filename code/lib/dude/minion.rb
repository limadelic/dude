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
      reason = call_reason(data)
      reason ? answer(data, reason) : change(data)
    rescue StandardError
      nil
    end

    private

    def answer(data, reason)
      Terminal.puts JSON.generate(output(data, reason))
      Terminal.flush
    end

    def change(data)
      input = @rule.hard_kill(data)
      return unless input

      Terminal.puts JSON.generate(updated(input))
      Terminal.flush
    end

    def updated(input)
      {
        hookSpecificOutput: { hookEventName: 'PreToolUse', updatedInput: input }
      }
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
