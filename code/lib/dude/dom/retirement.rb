require_relative '../dudes/roster'
require_relative 'store'

module Dude
  module Dom
    class Retirement
      def initialize(name, registry)
        @name = name
        @registry = registry
      end

      def remove
        Dude::Dudes::Roster.new.remove('doms', @name)
        puts "removed: #{text}"
      end

      def restore
        return unless marked?

        Dude::Dudes::Roster.new.restore('doms', @name)
        puts "back: #{text}"
      end

      private

      def marked?
        @registry.doms.dig(@name, 'removed')
      end

      def text
        Store.header({ 'emoji' => Store.icon(@name, @registry.doms) }, @name)
      end
    end
  end
end
