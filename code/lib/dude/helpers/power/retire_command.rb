require_relative '../../dom/retirement'
require_relative '../../dudes/sleep/park'
require_relative '../../dudes/roster'
require_relative 'attempt'
require_relative 'only_dom'
require_relative '../targets'

module Dude
  module Helpers
    module Power
      class RetireCommand
        def initialize(words, registry)
          @words = words
          @registry = registry
        end

        def remove
          targets = Targets.new(@words, @registry).call
          dom_row(@registry).remove if only_dom
          run(targets) { |dude| remove_dude(dude.name, dude.id) }
        end

        private

        def remove_dude(name, id)
          park(name, id)
          mark(name, id)
          puts "removed: #{name}"
        end

        def park(name, id)
          Dude::Dudes::Sleep::Park.new(name, id, dead: true).call
        rescue Dude::Dudes::Claude::Failed => e
          mark(name, id) unless e.is_a?(Dude::Dudes::Claude::Busy)
          raise
        end

        def mark(name, id)
          Dude::Dudes::Roster.new.remove('silos', name, id)
        end

        def dom_row(registry)
          Dude::Dom::Retirement.new(only_dom, registry)
        end

        def only_dom
          OnlyDom.new(@words).name
        end

        def run(targets)
          results = targets.map do |dude|
            Attempt.call(dude.name) { yield dude }
          end
          exit 1 if results.include?(false)
        end
      end
    end
  end
end
