require_relative '../../dom/store'
require_relative '../../dom/open_cards'
require_relative '../../terminal'

module Dude
  module Helpers
    module Notes
      class DomCards
        def initialize(name, registry)
          @name = name
          @registry = registry
        end

        def call
          store = Dude::Dom::Store.new(@registry)
          store.verify!(@name)
          path = store.load.find { _1['name'] == @name }['path']
          Terminal.puts Dude::Dom::OpenCards.new(path, @name).call
        end
      end
    end
  end
end
