require 'json'
require_relative 'terminal'
require_relative 'bar/input'
require_relative 'disk/launcher'
require_relative 'minion/desk'
require_relative 'minion/rule'

module Dude
  class Minion
    include Disk
    Input = Bar::Input

    def initialize(
      name, input = Input.new, rule = Rule.new(Desk.new(name)),
      launcher = Launcher.new
    )
      @input = input
      @rule = rule
      @launcher = launcher
    end

    def run
      data = call_data
      answer(data, call_reason(data))
      @launcher.start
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
