require_relative '../homes'
require_relative 'home_merge'
require_relative 'roster'

module Dude
  module Dudes
    class HomeMove
      def initialize(name, dom, registry)
        @name = name
        @dom_path = registry.doms.dig(dom, 'path')
        @registry = registry
      end

      def call
        return unless moves?

        HomeMerge.new(old, new).call
        Roster.new.rehome('silos', group, new)
      end

      private

      def row = @registry.roster[@name]

      def old = row&.dig('home')

      def new = Homes.make(@dom_path, @name)

      def moves?
        old && !row.key?('fork') && !old.start_with?("#{@dom_path}/") && own?
      end

      def own?
        @registry.roster.none? do |name, dude|
          dude['home'] == old && !group.include?(name)
        end
      end

      def group = @group ||= [@name, *forks]

      def forks
        @registry.roster.filter_map do |name, dude|
          name if dude['parent'] == @name
        end
      end
    end
  end
end
