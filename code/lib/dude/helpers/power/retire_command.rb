require_relative '../../dom/retirement'
require_relative '../../dudes/sleep/park'
require_relative '../../dudes/roster'
require_relative 'attempt'
require_relative 'only_dom'
require_relative 'restore'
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
          targets = removal_list
          dom_row(@registry).remove if only_dom
          run(targets) { |name, id, _row| remove_dude(name, id) }
        end

        def restore
          Restore.new(@words, @registry).call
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
          results = targets.map do |name, id, row|
            Attempt.call(name) { yield name, id, row }
          end
          exit 1 if results.include?(false)
        end

        def removal_list
          Targets.new(@words, @registry).call.map do |dude|
            [dude.name, dude.id, @registry.roster[dude.name]]
          end
        end
      end
    end
  end
end
