require_relative 'reader'
require_relative 'store'
require_relative 'lock'

module Dude
  module Dudes
    class Roster
      class Off
        def initialize(
          path = Reader.path, store: Store.new(path), lock: Lock.new(path)
        )
          @store = store
          @lock = lock
        end

        def hide(id, name)
          @lock.hold do
            data = @store.read
            (data['off'] ||= {})[id] = name
            @store.save(data)
          end
        end

        def show(name) = @lock.hold { unhide(name) }

        def names = @store.read.fetch('off', {}).values.compact

        def off?(id) = (@off ||= @store.read.fetch('off', {})).key?(id)

        private

        def unhide(name)
          data = @store.read
          gone = data.fetch('off', {}).select { |_, n| n == name }.keys
          return false if gone.empty?

          @store.save(data.merge('off' => data['off'].except(*gone)))
          true
        end
      end
    end
  end
end
