require_relative 'store'
require_relative 'open_cards'
require_relative '../../terminal'

module Dude
  module Dudes
    module Dom
      class Cards
        def initialize(name, registry)
          @name = name
          @registry = registry
        end

        def call
          store = Store.new(@registry)
          store.verify!(@name)
          path = store.load.find { _1['name'] == @name }['path']
          Terminal.puts OpenCards.new(path, @name).call
        end
      end
    end
  end
end
