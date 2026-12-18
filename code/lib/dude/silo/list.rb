require_relative '../loops/agents'
require_relative '../dom/assignment'
require_relative '../dom/rank'
require_relative '../dom/store'
require_relative '../transcript/silo_registry'
require_relative '../job/reader'
require_relative 'dons'
require_relative 'parentage'
require_relative 'selector'
require_relative 'session_colors'

module Dude
  module Silo
    class List
      UNMAPPED = '❔ no dom'
      EVERY = ->(_name) { true }

      def initialize(
        agents = Loops::Agents.new,
        store = Dom::Store.new,
        registry = Transcript::SiloRegistry.new.tap(&:load),
        jobs = Job::Reader.new,
        struck: false
      )
        @agents = agents
        @store = store
        @registry = registry
        @jobs = jobs
        @struck = struck
      end

      def call(type = nil, forks: false, dom: nil, silos: [], globs: [],
        sets: [], named: nil)
        listing(dom) do |name|
          parentage.matches?(name, type, forks) &&
            Selector.kept?(name, silos, globs, sets) &&
            (named.nil? || parentage.named?(name, named, forks))
        end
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

      def listing(only, &kept)
        doms, rows, placed = gather(kept)
        blocks = dom_blocks(doms, rows, placed, kept, only)
        (blocks + unmapped_block(placed, only)).join("\n")
      end

      def gather(kept)
        @colors = SessionColors.new(@jobs.call)
        doms = @store.load
        rows = @agents.rows('--all')
        [doms, rows, rows_by_dom(doms, unlisted(rows, kept))]
      end

      def unlisted(rows, kept)
        rows.reject { |row| @registry.roster.key?(row['name']) }
          .select { |row| kept.call(row['name']) }
      end

      def dom_blocks(doms, rows, placed, kept, only)
        byname = doms.to_h { |dom| [dom['name'], dom] }
        dom_order(doms, placed, kept, only, rows).flat_map do |name|
          dom = byname.fetch(name, { 'name' => name })
          dom_block(dom, rows, placed, kept)
        end
      end

      def unmapped_block(placed, only)
        return [] if only || !placed.key?(nil)

        [UNMAPPED, *placed[nil].map { |row| live_line(row) }]
      end

      def dom_order(doms, placed, kept, only, rows)
        rostered = listed(rows)
          .select { |name, _data| kept.call(name) }.values
        names = doms.map { |d| d['name'] }
        order = rostered.map { |d| d['dom'] } | (names & placed.keys)
        only ? order & [only] : order
      end

      def dom_block(dom, rows, placed, kept)
        lines = dom_lines(dom, rows, placed, kept)
        return [] if lines.empty?

        [Dom::Store.header(dom, dom['name']), *lines.map(&:last)]
      end

      def dom_lines(dom, rows, placed, kept)
        live = placed.fetch(dom['name'], []).map do |row|
          [row['name'], live_line(row)]
        end
        (roster_rows(dom['name'], rows, kept) + live)
          .sort_by { |key, _| Dom::Rank.of(key, lookup.don(dom)) }
      end

      def listed(rows)
        return @registry.roster if @struck

        lookup.without_gone(@registry.roster, rows)
      end

      def roster_rows(dom, rows, kept)
        listed(rows).filter_map do |name, data|
          next unless data['dom'] == dom && kept.call(name)

          live = rows.find { |row| row['name'] == name }
          [name, @colors.roster_line(name, data, live)]
        end
      end

      def live_line(row)
        @colors.paint(row['name'], row['sessionId'], '1')
      end

      def rows_by_dom(doms, rows)
        assignment = Dom::Assignment.new(doms)
        rows.group_by { |row| assignment.dom_of(row) }
      end

      def parentage = @parentage ||= Parentage.new(@registry.roster)

      def lookup = @dons ||= Dons.new(@registry)
    end
  end
end
