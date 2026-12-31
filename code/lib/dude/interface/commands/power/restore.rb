require_relative '../../../env'
require_relative '../../../terminal'
require_relative '../../../dudes/moves/aside'
require_relative '../../../dudes/roster'
require_relative '../../../dudes/roster/off'
require_relative 'only_dom'
require_relative 'pending'
require_relative '../../../dudes/sleep/relaunch'
require_relative '../../../dudes/moves/trash/back'
require_relative '../../../dudes/moves/trash/dom'

module Dude
  module Interface
    module Commands
      module Power
        class Restore
          Aside = Dudes::Moves::Aside
          Relaunch = Dudes::Sleep::Relaunch
          Back = Dudes::Moves::Trash::Back
          DomBack = Dudes::Moves::Trash::Dom
          Off = Dudes::Roster::Off
          Filters = Interface::Filters
          NAMED = Filters::NAMED
          include Dudes

          def initialize(words, registry, off: Off.new)
            @words = words
            @registry = registry
            @off = off
          end

          def call
            return back_off if off_back?
            return back_dudes if Back.new(name, @registry).call

            Aside.takeover(@registry, @words)
            back_dudes
          end

          private

          def back_dudes
            given = back_dom
            retired = @registry.retired
            targets = Pending.new(@words, retired, Env.session).call
            unmark_all(targets, retired, given)
            report(Relaunch.new(targets).call)
          end

          def back_dom
            dom = OnlyDom.new(@words).name
            dom ? DomBack.new(dom, @registry).call : []
          end

          def name = (@words - [NAMED, '-rm', 'on']).join(' ')

          def off_back? = @off.show(name)

          def back_off
            Terminal.puts "back: #{name}"
          end

          def unmark_all(targets, retired, given)
            OnlyDom.new(@words).row(retired)&.restore
            (given + targets.map(&:first)).each { |name| unmark(name) }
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
