require_relative '../loops/agents'
require_relative '../dom/assignment'
require_relative '../dom/rank'
require_relative '../dom/store'
require_relative '../transcript/silo_registry'
require_relative '../job/reader'
require_relative 'dons'
require_relative 'selector'
require_relative 'session_colors'

module Dude
  module Silo
    class List
      FORK_MARK = ' ⑂ '
      UNMAPPED = '❔ no dom'
      ANY_KIND = ->(_name, _kind) { true }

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
        @dons = Dons.new(registry)
      end

      def call(type = nil, dom: nil, silos: [], globs: [], sets: [],
        struck: false)
        listing(dom, struck) do |name, kind|
          (type.nil? || kind == type) && Selector.kept?(
            name, silos, globs,
            sets
          )
        end
      end

      def counts
        doms, rows, placed = gather(ANY_KIND)
        doms.to_h do |dom|
          [dom['name'], dom_lines(dom, rows, placed, ANY_KIND, false).size]
        end
      end

      def dons(name = nil)
        doms, rows, = gather(ANY_KIND)
        @dons.lines(doms, rows, @colors, name)
      end

      private

      def listing(only, struck, &kept)
        doms, rows, placed = gather(kept)
        blocks = dom_blocks(doms, rows, placed, kept, only, struck)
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
          .select { |row| kept.call(row['name'], fork?(row) ? 'fork' : nil) }
      end

      def dom_blocks(doms, rows, placed, kept, only, struck)
        byname = doms.to_h { |dom| [dom['name'], dom] }
        dom_order(doms, placed, kept, only, rows, struck).flat_map do |name|
          dom = byname.fetch(name, { 'name' => name })
          dom_block(dom, rows, placed, kept, struck)
        end
      end

      def unmapped_block(placed, only)
        return [] if only || !placed.key?(nil)

        [UNMAPPED, *placed[nil].map { |row| live_line(row) }]
      end

      def dom_order(doms, placed, kept, only, rows, struck)
        rostered = listed(rows, struck)
          .select { |name, d| kept.call(name, d['type']) }.values
        names = doms.map { |d| d['name'] }
        order = rostered.map { |d| d['dom'] } | (names & placed.keys)
        only ? order & [only] : order
      end

      def dom_block(dom, rows, placed, kept, struck)
        lines = dom_lines(dom, rows, placed, kept, struck)
        return [] if lines.empty?

        [Dom::Store.header(dom, dom['name']), *lines.map(&:last)]
      end

      def dom_lines(dom, rows, placed, kept, struck)
        live = placed.fetch(dom['name'], []).map do |row|
          [row['name'], live_line(row)]
        end
        (roster_rows(dom['name'], rows, kept, struck) + live)
          .sort_by { |key, _| Dom::Rank.of(key, @dons.don(dom)) }
      end

      def listed(rows, struck)
        @registry.roster.reject { |name, _| @dons.gone?(name, rows) && !struck }
      end

      def roster_rows(dom, rows, kept, struck)
        listed(rows, struck).filter_map do |name, data|
          next unless data['dom'] == dom && kept.call(name, data['type'])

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

      def fork?(row)
        row['name'].include?(FORK_MARK)
      end
    end
  end
end
