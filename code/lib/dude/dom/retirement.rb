require_relative '../dudes/roster'
require_relative 'store'
require_relative '../terminal'

module Dude
  module Dom
    def self.retirement(...) = Retirement.new(...)

    class Retirement
      def initialize(name, registry)
        @name = name
        @registry = registry
      end

      def remove
        Dudes.roster.remove('doms', @name)
        Terminal.puts "removed: #{text}"
      end

      def restore
        return unless marked?

        Dudes.roster.restore('doms', @name)
        Terminal.puts "back: #{text}"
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
