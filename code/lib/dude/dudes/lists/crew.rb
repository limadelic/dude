require_relative '../moves/aside'
require_relative '../sleep/parked'
require_relative '../roster/off'
require_relative 'dons'
require_relative 'predicates'

module Dude
  module Dudes
    module Lists
      class Crew
        Aside = Dudes::Moves::Aside
        Parked = Sleep::Parked
        Off = Dudes::Roster::Off

        def initialize(registry, struck, parentage, off = Off.new)
          @registry = registry
          @struck = struck
          @family = parentage
          @off = off
        end

        def doms(listed)
          @registry.all_doms
            .to_h { |name, row| [name, row.merge('name' => name)] }
            .merge(listed.to_h { |dom| [dom['name'], dom] })
        end

        def stranger?(live, row)
          !@registry.roster.key?(row['name']) &&
            !Aside.hidden?(@registry, live, row) &&
            !@off.off?(row['sessionId'])
        end

        def rows(kept, live, doms)
          kept = kept.with(predicates.of_live(live)) unless @struck
          shown.select { |name, _| kept.call(name, dom_of(name, doms)) }
        end

        def dom_of(name, doms) = (doms.keys & [parentage.dom(name)]).first

        def predicates = @predicates ||=
                           Predicates.new(shown, dons, parentage)

        def dons = @dons ||= Dons.new(@registry, Parked.new, parentage)

        private

        def parentage = @parentage ||= @family.call(shown)

        def shown = @struck ? @registry.known_rows : @registry.plain_roster
      end
    end
  end
end
