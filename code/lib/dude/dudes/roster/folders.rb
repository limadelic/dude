require_relative '../../env'
require_relative '../place'
require_relative '../dom/don_name'

module Dude
  module Dudes
    class Roster
      class Folders
        Place = Dudes::Place
        DonName = Dudes::Dom::DonName

        def initialize(owner, row, registry)
          @owner = owner
          @row = row
          @registry = registry
        end

        def all = [*order].compact

        private

        def order
          return idol if @row['type'] == 'idol'
          return [@row['home'], *dude(@owner), dom] if don?

          [@row['home'], *dude(@owner)]
        end

        def idol
          return [@row['home']] unless @owner.start_with?("#{@row['dom']}.")

          role = @owner.split('.').last
          [*dude(role), *dude("#{@row['dom']}.#{role}")]
        end

        def don?
          return false unless @row['dom']

          DonName.new(@row['dom'], @registry).call == @owner
        end

        def dude(name)
          Place.all(dom, name) if dom
        end

        def dom
          path = @registry.doms.dig(@row['dom'], 'path')
          Env.expand(Env.home_in(path)) if path
        end
      end
    end
  end
end
