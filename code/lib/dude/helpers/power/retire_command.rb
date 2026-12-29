require_relative '../../terminal'
require_relative '../../dudes/sleep/park'
require_relative '../../dudes/roster'
require_relative 'attempt'
require_relative 'only_dom'
require_relative 'drop_struck'
require_relative '../target/targets'

module Dude
  module Helpers
    module Power
      class RetireCommand
        Park = Dudes::Sleep::Park
        Failed = Dudes::Claude::Failed
        Busy = Dudes::Claude::Busy
        Roster = Dudes::Roster
        Targets = Helpers::Target::Targets

        def initialize(words, registry)
          @words = words
          @registry = registry
        end

        def remove
          struck = DropStruck.new(@words, @registry).call
          return print_struck(struck) if struck

          targets = Targets.new(@words, @registry).call
          OnlyDom.new(@words).row(@registry)&.remove
          run(targets) { |dude| remove_dude(dude.name, dude.id) }
        end

        private

        def print_struck(names)
          names.each { |name| Terminal.puts "removed: #{name}" }
        end

        def remove_dude(name, id)
          park(name, id)
          mark(name, id)
          Terminal.puts "removed: #{name}"
        end

        def park(name, id)
          Park.new(name, id, dead: true).call
        rescue Failed => e
          mark(name, id) unless e.is_a?(Busy)
          raise
        end

        def mark(name, id)
          Roster.new.remove('dudes', name, id)
        end

        def run(targets)
          results = targets.map do |dude|
            Attempt.call(dude.name) { yield dude }
          end
          Terminal.exit 1 if results.include?(false)
        end
      end
    end
  end
end
