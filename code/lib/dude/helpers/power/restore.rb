require_relative '../../dom/retirement'
require_relative '../../dudes/aside'
require_relative '../../dudes/roster'
require_relative 'only_dom'
require_relative 'pending'
require_relative 'relaunch'

module Dude
  module Helpers
    module Power
      class Restore
        def initialize(words, registry)
          @words = words
          @registry = registry
        end

        def call
          Dude::Dudes::Aside.takeover(@registry, @words)
          retired = @registry.retired
          targets = Pending.new(@words, retired, session_id).call
          unmark_all(targets, retired)
          report(Relaunch.new(targets).call)
        end

        private

        def unmark_all(targets, retired)
          dom_row(retired).restore if only_dom
          targets.each { |name, _id, _folder| unmark(name) }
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

        def session_id
          ENV['CLAUDE_CODE_SESSION_ID']
        end

        def dom_row(registry)
          Dude::Dom::Retirement.new(only_dom, registry)
        end

        def only_dom
          OnlyDom.new(@words).name
        end
      end
    end
  end
end
