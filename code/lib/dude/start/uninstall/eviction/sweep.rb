require_relative '../../../files'
require_relative '../dom_links'
require_relative '../job_orders'
require_relative '../leftover'
require_relative 'links'

module Dude
  module Start
    class Uninstall
      class Eviction
        class Sweep
          def initialize(home, folder, dom, notes, roster)
            @home = home
            @folder = folder
            @dom = dom
            @notes = notes
            @roster = roster
          end

          def run(rows, gone)
            @notes.concat(links(rows, gone.keys) + orders(gone))
            @notes.concat(Leftover.new(@home, @notes).run(rows))
          end

          private

          def links(rows, names)
            dom = DomLinks.new(@dom, @folder, @roster.doms, rows, names)
            Links.new(dom, @roster).run(names)
          end

          def orders(gone)
            return [] if gone.empty?

            ids = gone.values.filter_map { _1['id'] }
            JobOrders.new(@home, @folder, ids).run
          end
        end
      end
    end
  end
end
