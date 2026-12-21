require_relative '../silo/park'
require_relative '../silo/unpark'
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
        results = Targets.new(@words, @registry).call.map do |silo|
          next Attempt.no_session(silo.name) unless silo.id

          Attempt.call(silo.name) { wake(silo) }
        end
        exit 1 if results.include?(false)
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

      def wake(silo)
        done = Dude::Silo::Unpark.new(silo.name).call ||
          Dude::Silo::Wake.new(silo.id, folder(silo)).call
        puts done ? "on: #{silo.name}" : "#{silo.name} is on already"
      end

      def caller?(silo) = silo.id == ENV['CLAUDE_CODE_SESSION_ID']

      def folder(silo) = @registry.doms.dig(silo.dom, 'path')
    end
  end
end
