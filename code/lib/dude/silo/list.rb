require_relative '../loops/agents'
require_relative '../dom/assignment'
require_relative '../dom/don'
require_relative '../dom/rank'
require_relative '../dom/store'
require_relative '../transcript/silo_registry'
require_relative '../job/reader'
require_relative 'session_colors'

module Dude
  module Silo
    class List
      FORK_MARK = ' ⑂ '
      UNMAPPED = '❔ no dom'
      ANY_KIND = ->(_kind) { true }

      def initialize(
        agents = Loops::Agents.new,
        store = Dom::Store.new,
        registry = Transcript::SiloRegistry.new,
        jobs = Job::Reader.new
      )
        @agents = agents
        @store = store
        @registry = registry
        @jobs = jobs
      end

      def call(type = nil, dom: nil)
        listing(dom) { |kind| type.nil? || kind == type }
      end

      def counts
        doms, rows, placed = gather(ANY_KIND)
        doms.to_h do |dom|
          [dom['name'], dom_lines(dom, rows, placed, ANY_KIND).size]
        end
      end

      private

      def listing(only, &kept)
        doms, rows, placed = gather(kept)
        blocks = dom_blocks(doms, rows, placed, kept, only)
        (blocks + unmapped_block(placed, only)).join("\n")
      end

      def gather(kept)
        @registry.load
        @colors = SessionColors.new(@jobs.call)
        doms = @store.load
        rows = @agents.rows('--all')
        [doms, rows, rows_by_dom(doms, unlisted(rows, kept))]
      end

      def unlisted(rows, kept)
        rows.reject { |row| @registry.roster.key?(row['name']) }
          .select { |row| kept.call(fork?(row) ? 'fork' : nil) }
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
        rostered = listed(rows).values.select { |d| kept.call(d['type']) }
        names = doms.map { |d| d['name'] }
        order = rostered.map { |d| d['dom'] } | (names & placed.keys)
        only ? order & [only] : order
      end

      def dom_block(dom, rows, placed, kept)
        lines = dom_lines(dom, rows, placed, kept)
        return [] if lines.empty?

        emoji = dom['label'].to_s.scan(Dom::Store::EMOJI).join
        ["#{emoji} #{dom['name']}".strip, *lines.map(&:last)]
      end

      def dom_lines(dom, rows, placed, kept)
        live = placed.fetch(dom['name'], []).map do |row|
          [row['name'], live_line(row)]
        end
        (roster_rows(dom['name'], rows, kept) + live)
          .sort_by { |key, _| Dom::Rank.of(key, don(dom)) }
      end

      def don(dom)
        return dom['name'] unless dom['label']

        Dom::Don.new(File.expand_path(dom['label'])).name || dom['name']
      end

      def listed(rows)
        @registry.roster.reject do |name, data|
          data['type'] == 'fork' && rows.none? { |row| row['name'] == name }
        end
      end

      def roster_rows(dom, rows, kept)
        listed(rows).filter_map do |name, data|
          next unless data['dom'] == dom && kept.call(data['type'])

          live = rows.find { |row| row['name'] == name }
          [name, roster_line(name, data, live)]
        end
      end

      def roster_line(name, data, live)
        return @colors.paint(name, live['sessionId']) if live

        @colors.paint(name, data['id'], '9')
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
