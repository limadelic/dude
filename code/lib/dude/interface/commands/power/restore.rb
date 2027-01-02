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
          Known = Dudes::Lists::Known
          Filters = Interface::Filters
          NAMED = Filters::NAMED
          include Dudes

          def self.on_already(name) = "#{name} is on already"

          def initialize(
            words, registry, off: Off.new, known: Known.new(registry)
          )
            @words = words
            @registry = registry
            @off = off
            @known = known
          end

          def call
            return back_off if off_back?
            return back_dudes if back.call
            return print_on if live_asked?
            return print_off if off_row?

            take_over
          end

          private

          def back = @back ||= Back.new(name, @registry)

          def live_asked?
            @known.live.include?(name) &&
              (back.refused? || !Aside.names(@registry).include?(name))
          end

          def off_row? = back.refused? && @registry.roster.key?(name)

          def print_on = Terminal.puts Restore.on_already(name)

          def print_off = report([[name, :failed, "#{name} is off"]])

          def take_over
            Aside.takeover(@registry, @words) unless back.refused?
            back_dudes
          end

          def back_dudes
            given, retired = back_dom, @registry.retired
            list = targets(retired)
            good, refused = split(list)
            unmark_all(good, retired, given, refused)
            report(ordered(list, good, refused))
          end

          def ordered(list, good, refused)
            results = relaunch(good, refused) + refused.map(&method(:refusal))
            results.sort_by { |name, *| list.map(&:first).index(name) }
          end

          def targets(retired) = Pending.new(@words, retired, Env.session).call

          def split(list) = list.partition { |_, id| Back.sessioned?(id) }

          def relaunch(good, refused)
            return [] if good.empty? && refused.any?

            Relaunch.new(good).call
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

          def unmark_all(good, retired, given, refused)
            keep = given.empty? && good.empty? && refused.any?
            OnlyDom.new(@words).row(retired)&.restore unless keep
            (given + good.map(&:first)).each { |name| unmark(name) }
          end

          def unmark(name)
            Roster.new.restore('dudes', name)
          end

          def report(results)
            results.each { |result| Terminal.puts back_line(result) }
            failed = results.any? { |_name, status, _value| status == :failed }
            Terminal.exit 1 if failed
          end

          def refusal((name, id, _folder))
            [name, :failed, "#{name} has no session#{' to bring back' if id}"]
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
