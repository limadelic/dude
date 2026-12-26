require 'json'
require_relative 'local/resolver'
require_relative 'local/session'
require_relative 'minion_clock'
require_relative 'transcript/dude_registry'
require_relative 'dudes/parked'

module Dude
  class Minion
    TOOLS = %w[Bash Edit Write].freeze
    FREE = %w[SendMessage StructuredOutput].freeze
    TIME_UP = 'time is up: report what is done and ' \
              'what is left, then stop'.freeze

    def initialize(name, home = Dude::Local::Session.home)
      @name = name
      @home = home
    end

    def run
      reason = reason_of(JSON.parse(input))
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

    def input
      return '' unless IO.select([$stdin], nil, nil, 1)

      $stdin.read
    end

    def reason_of(data)
      return unless data.is_a?(Hash)

      name = target(data['session_id'])
      return unless name
      return 'send the minion' if main?(data) && !own_local?(data, name)

      TIME_UP if late?(data)
    end

    def target(id)
      name = owner(id)
      name if @name ? name == @name : dude?(name)
    end

    def dude?(name)
      name == 'dude' || known.include?(name) || parked.key?(name)
    end

    def known
      path = File.join(@home, 'dude', 'roster.json')
      Transcript::DudeRegistry.new(path).tap(&:load).known
    end

    def parked
      Dudes::Parked.new(File.join(@home, 'dude', 'off.json')).read
    end

    def own_local?(data, name)
      data['tool_name'] != 'Bash' && own?(data['tool_input']['file_path'], name)
    rescue StandardError
      false
    end

    def own?(path, name)
      return false unless File.absolute_path?(path)

      own = File.realdirpath(Dude::Local::Resolver.path_of(name))
      [path, File.expand_path(path)].all? { File.realdirpath(_1) == own }
    end

    def main?(data)
      TOOLS.include?(data['tool_name']) && !data.key?('agent_id')
    end

    def late?(data)
      return false if FREE.include?(data['tool_name']) || !data.key?('agent_id')

      MinionClock.new(log_of(data)).late?
    end

    def log_of(data)
      base = data.fetch('transcript_path').delete_suffix('.jsonl')
      File.join(base, 'subagents', "agent-#{data['agent_id']}.jsonl")
    end

    def owner(id) = Dude::Local::Session.new(id, @home).name
  end
end
