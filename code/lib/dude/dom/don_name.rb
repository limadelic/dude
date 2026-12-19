require_relative 'don'
require_relative 'store'

module Dude
  module Dom
    class DonName
      def initialize(name, registry)
        @name = name
        @registry = registry
      end

      def call
        silo_don || claimed_don || @name
      end

      private

      def silo_don
        @registry.doms.dig(@name, 'don') || same_name_silo
      end

      def same_name_silo
        @name if @registry.roster.key?(@name)
      end

      def claimed_don
        store = Store.new(@registry)
        dom = store.load.find { |entry| entry['name'] == @name }
        path = store.path_of(dom) if dom
        Don.new(path).name if path
      end
    end
  end
end
