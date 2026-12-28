require_relative '../../env'
require_relative '../../terminal'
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
          OnlyDom.new(@words).row(retired)&.restore
          targets.each { |name, _id, _folder| unmark(name) }
        end

        def unmark(name)
          Dude::Dudes::Roster.new.restore('dudes', name)
        end

        def report(results)
          results.each { |result| Terminal.puts back_line(result) }
          failed = results.any? { |_name, status, _value| status == :failed }
          Terminal.exit 1 if failed
        end

        def back_line((name, status, value))
          return value if status == :failed

          "back: #{name}"
        end

        def session_id
          Env.session
        end
      end
    end
  end
end
