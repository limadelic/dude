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
            labels(from).each { @folder.aim(File.basename(_1), to) }
          end

          private

          def labels(from)
            @store.load.filter_map { _1['label'] if own?(_1, from) }
              .reject { File.basename(_1) == @name }
          end

          def own?(dom, from)
            return true if dom['name'] == @name

            Branch.parent(dom['name']) == @name && follows?(dom, from)
          end

          def follows?(fork, from)
            link = @folder.target(File.basename(fork['label']))
            [@name, from].include?(link)
          end
        end
      end
    end
  end
end
