require_relative 'folders'
require_relative 'history'
require_relative 'lock'
require_relative 'owners'
require_relative 'snapshot'
require_relative 'store'

module Dude
  module Usage
    module Disk
      class Measure
        def initialize(
          lock = Lock.new, store = Store.new, folders = Folders.new
        )
          @lock = lock
          @store = store
          @folders = folders
        end

        def call(&show)
          @lock.hold do
            save(&show)
            true
          end
        end

        private

        def save(&show)
          snap = Snapshot.new(@folders).take(&show)
          history = History.new(@store.state, snap, @folders)
          @store.log(history.lines(Owners.new(@store.dudes)))
          @store.save(history.state)
        end
      end
    end
  end
end
