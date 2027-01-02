require_relative '../branch'
require_relative 'place'

module Dude
  module Dudes
    module Dom
      module Jobs
        class Relabel
          def initialize(name, folder, store)
            @name = name
            @folder = folder
            @store = store
          end

          def call(from, dir)
            to = Place.home?(dir) ? from : @name
            doms = own(own_place)
            doms.each { @folder.aim(File.basename(_1['label']), to) }
            doms.map { _1['name'] } - [@name]
          end

          private

          def own_place
            label = @store.load.find { _1['name'] == @name }['label']
            label && @folder.target(File.basename(label))
          end

          def own(place)
            @store.load.select { own?(_1, place) && labeled?(_1) }
          end

          def labeled?(dom)
            label = dom['label']
            label && File.basename(label) != @name
          end

          def own?(dom, place)
            return true if dom['name'] == @name

            Branch.parent(dom['name']) == @name && follows?(dom, place)
          end

          def follows?(fork, place)
            link = @folder.target(File.basename(fork['label']))
            [@name, place].include?(link)
          end
        end
      end
    end
  end
end
