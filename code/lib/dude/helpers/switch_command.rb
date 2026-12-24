require_relative '../silo/park'
require_relative '../silo/start_folder'
require_relative 'attempt'
require_relative 'relaunch'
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
        targets = Targets.new(@words, @registry).call
        results = Relaunch.new(targets.map { |silo| launch(silo) }).call
        results.each { |result| puts line(result) }
        exit 1 if results.any? { |_name, status, _value| status == :failed }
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

      def launch(silo) = [silo.name, silo.id, folder(silo)]

      def line((name, status, value))
        return "#{name} is on already" if status == :on
        return "on: #{name}" if status == :launched

        "failed: #{value}"
      end

      def caller?(silo) = silo.id == ENV['CLAUDE_CODE_SESSION_ID']

      def folder(silo)
        Dude::Silo::StartFolder.of(silo.name, silo.dom, @registry)
      end
    end
  end
end
