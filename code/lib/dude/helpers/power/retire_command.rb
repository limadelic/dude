require_relative '../../dom/retirement'
require_relative '../../dudes/aside'
require_relative '../../dudes/sleep/park'
require_relative '../../dudes/roster'
require_relative 'attempt'
require_relative 'only_dom'
require_relative 'pending'
require_relative 'relaunch'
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
          targets = removal_targets
          dom_row(@registry).remove if only_dom
          run(targets) { |name, id, _row| remove_dude(name, id) }
        end

        def restore
          Dude::Dudes::Aside.takeover(@registry, @words)
          retired = @registry.retired
          targets = pending(retired)
          unmark_all(targets, retired)
          report(Relaunch.new(targets).call)
        end

        private

        def pending(retired)
          Pending.new(@words, retired, ENV['CLAUDE_CODE_SESSION_ID']).call
        end

        def unmark_all(targets, retired)
          dom_row(retired).restore if only_dom
          targets.each { |name, _id, _folder| unmark(name) }
        end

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

        def unmark(name)
          Dude::Dudes::Roster.new.restore('silos', name)
        end

        def report(results)
          results.each { |result| puts back_line(result) }
          exit 1 if results.any? { |_name, status, _value| status == :failed }
        end

        def back_line((name, status, value))
          return "failed: #{value}" if status == :failed

          "back: #{name}"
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

        def removal_targets
          Targets.new(@words, @registry).call.map do |dude|
            [dude.name, dude.id, @registry.roster[dude.name]]
          end
        end
      end
    end
  end
end
