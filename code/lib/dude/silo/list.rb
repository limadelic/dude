require_relative '../loops/agents'
require_relative '../dom/assignment'
require_relative '../dom/store'
require_relative '../transcript/silo_registry'
require_relative '../job/reader'
require_relative 'dons'
require_relative 'session_colors'

module Dude
  module Silo
    class List
      def initialize(
        agents = Loops::Agents.new,
        store = Dom::Store.new,
        registry = Transcript::SiloRegistry.new.tap(&:load),
        jobs = Job::Reader.new
      )
        @agents = agents
        @store = store
        @registry = registry
        @jobs = jobs
      end

      def counts
        doms, rows, placed = gather
        doms.to_h do |dom|
          name = dom['name']
          [name, listed(rows, name) + placed.fetch(name, []).size]
        end
      end

      def dons
        doms, rows, = gather
        lookup.lines(doms, rows, @colors)
      end

      private

      def gather
        @colors = SessionColors.new(@jobs.call)
        doms = @store.load
        rows = @agents.rows('--all')
        [doms, rows, unlisted(rows, Dom::Assignment.new(doms))]
      end

      def unlisted(rows, assignment)
        rows.reject { |row| @registry.roster.key?(row['name']) }
          .reject { |row| @registry.removed.include?(row['name']) }
          .group_by { |row| assignment.dom_of(row) }
      end

      def listed(rows, dom)
        @registry.roster.count do |name, data|
          data['dom'] == dom && !lookup.gone?(@registry.roster, name, rows)
        end
      end

      def lookup = @dons ||= Dons.new(@registry)
    end
  end
end
