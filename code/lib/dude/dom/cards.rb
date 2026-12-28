require_relative 'store'
require_relative 'open_cards'
require_relative '../terminal'

module Dude
  module Dom
    def self.cards(...) = Cards.new(...)

    class Cards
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
