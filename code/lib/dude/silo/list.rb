require_relative '../loops/agents'
require_relative '../dom/assignment'
require_relative '../dom/rank'
require_relative '../dom/store'
require_relative '../transcript/silo_registry'
require_relative '../job/reader'
require_relative 'dons'
require_relative 'keep'
require_relative 'predicates'
require_relative 'session_colors'

module Dude
  module Silo
    class List
      EVERY = Keep.new([])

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
        doms, rows, placed = gather(EVERY)
        doms.to_h do |dom|
          [dom['name'], dom_lines(dom, rows, placed, EVERY).size]
        end
      end

      def dons(name = nil)
        doms, rows, = gather(EVERY)
        lookup.lines(doms, rows, @colors, name)
      end

      private

      def gather(kept)
        @colors = SessionColors.new(@jobs.call)
        doms = @store.load
        rows = @agents.rows('--all')
        assignment = Dom::Assignment.new(doms)
        [doms, rows, unlisted(rows, kept, assignment)]
      end

      def unlisted(rows, kept, assignment)
        rows.reject { |row| @registry.roster.key?(row['name']) }
          .reject { |row| @registry.removed.include?(row['name']) }
          .select { |row| kept.call(row['name'], assignment.dom_of(row)) }
          .group_by { |row| assignment.dom_of(row) }
      end

      def dom_lines(dom, rows, placed, kept)
        live = placed.fetch(dom['name'], []).map do |row|
          [row['name'], live_line(row)]
        end
        (roster_rows(dom['name'], rows, kept) + live)
          .sort_by { |key, _| Dom::Rank.of(key, lookup.don(dom)) }
      end

      def listed(rows, kept)
        roster_kept = kept.with(predicates.of_live(rows))
        @registry.roster.select do |name, data|
          roster_kept.call(name, data['dom'])
        end
      end

      def roster_rows(dom, rows, kept)
        listed(rows, kept.with(predicates.of_dom(dom))).map do |name, data|
          live = rows.find { |row| row['name'] == name }
          [name, @colors.roster_line(name, data, live)]
        end
      end

      def live_line(row)
        @colors.paint(row['name'], row['sessionId'], '1')
      end

      def predicates = @predicates ||= Predicates.new(@registry.roster, lookup)

      def lookup = @dons ||= Dons.new(@registry)
    end
  end
end
