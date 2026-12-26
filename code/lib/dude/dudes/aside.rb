require_relative 'name_taken'
require_relative 'rename'
require_relative 'roster'
require_relative '../loops/agents'

module Dude
  module Dudes
    class Aside
      Named = Struct.new(:name)

      def self.takeover(registry, words)
        live = Loops::Agents.new.rows('--all')
        (registry.removed_rows.keys & words).each do |name|
          id = registry.removed_rows.dig(name, 'id')
          new(name, registry).call if held?(live, name, id)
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

      def initialize(name, registry)
        @name = name
        @registry = registry
      end

      def call
        free = next_free
        Rename.new([Named.new(@name)], free, @registry).call
        Roster.new.mark_was(free, @name)
        free
      end

      private

      def next_free
        live = Loops::Agents.new.rows('--all')
        (1..).lazy
          .map { |n| "#{base}#{n}" }
          .find { |name| free?(name, live) }
      end

      def free?(name, live)
        !NameTaken.new(name, @registry, live).call && !folder?(name)
      end

      def base = @name.sub(/\d+\z/, '')

      def folder?(name)
        home = @registry.removed_rows.dig(@name, 'home')
        home && File.exist?(File.join(File.dirname(home), name))
      end
    end
  end
end
