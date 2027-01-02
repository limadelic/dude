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
            place = own_place
            to = Place.home?(dir) ? from : @name
            labels(place).each { @folder.aim(File.basename(_1), to) }
          end

          private

          def own_place
            label = @store.load.find { _1['name'] == @name }['label']
            label && @folder.target(File.basename(label))
          end

          def labels(place)
            @store.load.filter_map { _1['label'] if own?(_1, place) }
              .reject { File.basename(_1) == @name }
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
