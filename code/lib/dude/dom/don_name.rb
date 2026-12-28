require_relative 'don'
require_relative 'store'

module Dude
  module Dom
    def self.don_name(...) = DonName.new(...)

    class DonName
      def initialize(name, registry)
        @name = name
        @registry = registry
      end

      def call
        dude_don || claimed_don || @name
      end

      private

      def dude_don
        @registry.doms.dig(@name, 'don') || namesake
      end

      def namesake
        @name if @registry.roster.key?(@name)
      end

      def claimed_don
        store = Dom.store(@registry)
        dom = store.load.find { |entry| entry['name'] == @name }
        path = store.path_of(dom) if dom
        Dom.don(path).name if path
      end
    end
  end
end
