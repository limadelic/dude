require 'json'
require_relative 'terminal'
require_relative 'bar/input'
require_relative 'disk/launcher'
require_relative 'minion/desk'
require_relative 'minion/rule'

module Dude
  class Minion
    def initialize(
      name, input = Dude::Bar::Input.new, rule = Rule.new(Desk.new(name)),
      launcher = Disk::Launcher.new
    )
      @input = input
      @rule = rule
      @launcher = launcher
    end

    def run
      reason = call_reason
      answer(reason) if reason
      @launcher.start
    rescue StandardError
      nil
    end

    private

    def answer(reason)
      Terminal.puts JSON.generate(deny(reason))
      Terminal.flush
    end

    def call_reason
      @rule.reason(JSON.parse(@input.read))
    rescue StandardError
      nil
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
