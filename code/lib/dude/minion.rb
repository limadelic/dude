require 'json'
require_relative 'display/bar/input'
require_relative 'local/session'
require_relative 'minion/agent'
require_relative 'minion/clock'
require_relative 'minion/definitions'
require_relative 'minion/own'
require_relative 'minion/path'
require_relative 'minion/refusal'
require_relative 'minion/target'
require_relative 'transcript/dude_registry'
require_relative 'dudes/sleep/parked'

module Dude
  class Minion
    TIME_UP = 'time is up: report what is done and ' \
              'what is left, then stop'.freeze

    def initialize(
      name, input = Display::Bar::Input.new, home = Dude::Local::Session.home
    )
      @name = name
      @input = input
      @home = home
    end

    def run
      reason = reason_of(JSON.parse(@input.read))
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

    def reason_of(data)
      return unless data.is_a?(Hash)

      name = target(data['session_id'])
      return unless name
      return refusal(data, name) unless data.key?('agent_id')

      TIME_UP if late?(data)
    end

    def refusal(data, name)
      return if own?(data, name) || free_read?(data)
      return agent_reason(data) if agent?(data)

      Refusal.new(data['tool_name']).reason
    end

    def agent?(data) = data['tool_name'] == 'Agent'

    def own?(data, name)
      Own.new(name).local?(data['tool_name'], data['tool_input'])
    end

    def agent_reason(data)
      definitions = Definitions.new(@home, data['cwd'])
      Agent.new(data['tool_input'], definitions).reason
    end

    def free_read?(data)
      data['tool_name'] == 'Read' &&
        Path.new(data.dig('tool_input', 'file_path'), data['cwd']).free?
    end

    def target(id)
      session = Dude::Local::Session.new(id, @home)
      Target.new(@name, session, roster, parked).name
    end

    def roster
      Transcript::DudeRegistry.new(File.join(@home, 'dude', 'roster.json'))
    end

    def parked
      Dudes::Sleep::Parked.new(File.join(@home, 'dude', 'off.json'))
    end

    def late?(data)
      return false if Refusal.new(data['tool_name']).free?

      Clock.new(File.foreach(log_of(data))).late?
    end

    def log_of(data)
      base = data.fetch('transcript_path').delete_suffix('.jsonl')
      File.join(base, 'subagents', "agent-#{data['agent_id']}.jsonl")
    end
  end
end
