require_relative 'birth/name_taken'
require_relative 'moves/rename'
require_relative 'roster'
require_relative 'moves/mv_names'
require_relative '../loops/agents'

module Dude
  module Dudes
    class Aside
      Named = Struct.new(:name)

      def self.takeover(registry, words)
        plan(registry, words).each do |name, free|
          new(name, registry).call(free)
        end
      end

      def self.plan(registry, words)
        held = held_names(registry, words)
        held.each_with_object([]) do |name, plan|
          plan << [name, free_name(name, registry, plan.map(&:last))]
        end
      end

      def self.held_names(registry, words)
        live = Loops::Agents.new.rows('--all')
        (registry.removed_rows.keys & words).select do |name|
          held?(live, name, registry.removed_rows.dig(name, 'id'))
        end
      end

      def self.taken?(name, registry, rows, home)
        return true if held?(rows, name, registry.removed_rows.dig(name, 'id'))

        path = home.path
        File.exist?(path) && path != registry.removed_rows.dig(name, 'home')
      end

      def self.hidden?(registry, live, row)
        name = row['name']
        id = registry.removed_rows.dig(name, 'id')
        registry.removed.include?(name) &&
          (!held?(live, name, id) || row['sessionId'] == id)
      end

      def self.held?(live, name, id)
        live.any? do |job|
          job['name'] == name && job['sessionId'] != id &&
            job['state'] != 'stopped'
        end
      end

      def self.names(registry)
        registry.removed +
          registry.removed_rows.values.filter_map { |row| row['was'] }
      end

      def self.free_name(name, registry, taken)
        live = Loops::Agents.new.rows('--all')
        (1..).lazy.map { |n| "#{name.sub(/\d+\z/, '')}#{n}" }
          .find { |free| free?(free, name, registry, live, taken) }
      end

      def self.free?(free, name, registry, live, taken)
        home = registry.removed_rows.dig(name, 'home')
        !taken.include?(free) &&
          !Birth::NameTaken.new(free, registry, live).call &&
          !(home && File.exist?(File.join(File.dirname(home), free)))
      end

      def initialize(name, registry)
        @name = name
        @registry = registry
      end

      def call(free = Aside.free_name(@name, @registry, []))
        shared = move(free)
        Moves::MvNames.new(
          shared ? nil : Moves::MvNames.removed_home(free),
          @name, free
        ).call
        Roster.new.mark_was(free, @name)
        free
      end

      private

      def move(free)
        rename = Moves::Rename.new([Named.new(@name)], free, @registry)
        rename.shared_home?.tap { rename.call }
      end
    end
  end
end
