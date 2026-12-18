require_relative '../loops/agents'
require_relative '../dom/assignment'
require_relative '../dom/store'
require_relative '../transcript/silo_registry'

module Dude
  module Silo
    class List
      FORK_MARK = ' ⑂ '
      UNMAPPED = '❔ no dom'

      def initialize(
        agents = Loops::Agents.new,
        store = Dom::Store.new,
        registry = Transcript::SiloRegistry.new
      )
        @agents = agents
        @store = store
        @registry = registry
      end

      def call(type = nil, dom: nil)
        listing(dom) { |kind| keep?(kind, type) }
      end

      private

      def keep?(kind, type)
        type ? kind == type || kind.nil? : kind != 'fork'
      end

      def listing(dom, &kept)
        @registry.load
        doms = @store.load
        rows = @agents.rows('--all')
        placed = rows_by_dom(doms, unlisted(rows, kept))
        blocks(doms, rows, placed, kept, dom).join("\n")
      end

      def unlisted(rows, kept)
        rows.select do |row|
          kept.call(live_kind(row)) && !@registry.roster.key?(row['name'])
        end
      end

      def live_kind(row)
        fork?(row) ? 'fork' : nil
      end

      def blocks(doms, rows, placed, kept, dom)
        names = rows.map { |row| row['name'] }
        headers = doms.to_h { |item| [item['name'], header(item)] }
        dom_blocks(doms, headers, names, placed, kept, dom) +
          unmapped_block(placed, dom)
      end

      def dom_blocks(doms, headers, names, placed, kept, dom)
        dom_order(doms, placed, kept, dom).flat_map do |item|
          dom_block(item, headers, names, placed, kept)
        end
      end

      def unmapped_block(placed, dom)
        return [] if dom || !placed.key?(nil)

        [UNMAPPED, *bold_lines(placed[nil])]
      end

      def header(dom)
        "#{dom['label'].to_s.scan(Dom::Store::EMOJI).join} #{dom['name']}".strip
      end

      def dom_order(doms, placed, kept, dom)
        rostered = @registry.roster.values.select { |d| kept.call(d['type']) }
        names = doms.map { |d| d['name'] }
        order = rostered.map { |d| d['dom'] } | (names & placed.keys)
        dom ? order & [dom] : order
      end

      def dom_block(dom, headers, names, placed, kept)
        live = placed.fetch(dom, [])
        lines = [*roster_lines(dom, names, kept), *bold_lines(live)]
        return [] if lines.empty?

        [headers.fetch(dom, dom), *lines]
      end

      def roster_lines(dom, names, kept)
        @registry.roster.filter_map do |name, data|
          next unless data['dom'] == dom && kept.call(data['type'])

          names.include?(name) ? "  #{name}" : "  \e[9m#{name}\e[0m"
        end
      end

      def bold_lines(rows)
        rows.map { |row| "  \e[1m#{row['name']}\e[0m" }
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
