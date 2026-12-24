require_relative '../silo/park'
require_relative '../silo/revive'
require_relative '../silo/wake'
require_relative 'attempt'
require_relative 'targets'

module Dude
  module Helpers
    class SwitchCommand
      def initialize(words, registry)
        @words = words
        @registry = registry
      end

      def off
        run { |silo| stop(silo) }
      end

      def on
        starts = Targets.new(@words, @registry).call.map { |silo| start(silo) }
        waits = Dude::Silo::Revive.new(launches(starts)).call
        starts.each { |start| puts line(start, waits) }
        exit 1 if failed?(starts) || waits.any?
      end

      private

      def run
        results = Targets.new(@words, @registry).call.map do |silo|
          Attempt.call(silo.name) { yield silo }
        end
        exit 1 if results.include?(false)
      end

      def stop(silo)
        done = park(silo)
        return puts("#{silo.name} is off already") unless done

        puts "off: #{silo.name}" unless caller?(silo)
      end

      def park(silo)
        Dude::Silo::Park.new(silo.name, silo.id).call do
          announce(silo) if caller?(silo)
        end
      end

      def announce(silo)
        puts "off: #{silo.name}"
        $stdout.flush
      end

      def start(silo)
        return [silo.name, :failed, "no session: #{silo.name}"] unless silo.id

        job = Dude::Silo::Wake.new(silo.name, silo.id, folder(silo)).call
        [silo.name, job ? :launched : :on, job]
      rescue Dude::Silo::Claude::Failed => e
        [silo.name, :failed, "#{silo.name}: #{e.message}"]
      end

      def launches(starts)
        found = starts.select { |_name, status, _job| status == :launched }
        found.to_h { |name, _status, job| [name, job] }
      end

      def failed?(starts)
        starts.any? { |_name, status, _job| status == :failed }
      end

      def line((name, status, value), waits)
        return "#{name} is on already" if status == :on
        return "failed: #{value}" if status == :failed
        return "on: #{name}" unless waits.key?(name)

        limit = Dude::Silo::Revive::LIMIT
        "failed: #{name}: not live after #{limit} s, state #{waits[name]}"
      end

      def caller?(silo) = silo.id == ENV['CLAUDE_CODE_SESSION_ID']

      def folder(silo) = @registry.doms.dig(silo.dom, 'path')
    end
  end
end
