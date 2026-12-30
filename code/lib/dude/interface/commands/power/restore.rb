require_relative '../../../env'
require_relative '../../../terminal'
require_relative '../../../dudes/moves/aside'
require_relative '../../../dudes/roster'
require_relative 'only_dom'
require_relative 'pending'
require_relative '../../../dudes/sleep/relaunch'

module Dude
  module Interface
    module Commands
      module Power
        class Restore
          Aside = Dudes::Moves::Aside
          Relaunch = Dudes::Sleep::Relaunch
          include Dudes

          def initialize(words, registry)
            @words = words
            @registry = registry
          end

          def call
            Aside.takeover(@registry, @words)
            retired = @registry.retired
            targets = Pending.new(@words, retired, Env.session).call
            unmark_all(targets, retired)
            report(Relaunch.new(targets).call)
          end

          private

          def unmark_all(targets, retired)
            OnlyDom.new(@words).row(retired)&.restore
            targets.each { |name, _id, _folder| unmark(name) }
          end

          def unmark(name)
            Roster.new.restore('dudes', name)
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
        end
      end
    end
  end
end
