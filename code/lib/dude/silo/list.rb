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

      def call
        listing { |data| data['type'] != 'fork' }
      end

      def solos
        listing { |data| data['type'] == 'solo' }
      end

      private

      def listing(&listed)
        @registry.load
        doms = @store.load
        rows = @agents.rows('--all')
        placed = rows_by_dom(doms, unlisted(rows))
        blocks(doms, rows, placed, listed).join("\n")
      end

      def unlisted(rows)
        rows.reject { |row| fork?(row) || @registry.roster.key?(row['name']) }
      end

      def blocks(doms, rows, placed, listed)
        names = rows.map { |row| row['name'] }
        headers = doms.to_h { |dom| [dom['name'], header(dom)] }
        dom_blocks(doms, headers, names, placed, listed) +
          unmapped_block(placed)
      end

      def dom_blocks(doms, headers, names, placed, listed)
        dom_order(doms, placed).flat_map do |dom|
          dom_block(dom, headers, names, placed, listed)
        end
      end

      def unmapped_block(placed)
        return [] unless placed.key?(nil)

        [UNMAPPED, *bold_lines(placed[nil])]
      end

      def header(dom)
        "#{dom['label'].to_s.scan(Dom::Store::EMOJI).join} #{dom['name']}".strip
      end

      def dom_order(doms, placed)
        rostered = @registry.roster.values.reject { |d| d['type'] == 'fork' }
        names = doms.map { |d| d['name'] }
        rostered.map { |d| d['dom'] } | (names & placed.keys)
      end

      def dom_block(dom, headers, names, placed, listed)
        live = placed.fetch(dom, [])
        lines = [*roster_lines(dom, names, listed), *bold_lines(live)]
        return [] if lines.empty?

        [headers.fetch(dom, dom), *lines]
      end

      def roster_lines(dom, names, listed)
        @registry.roster.filter_map do |name, data|
          next unless data['dom'] == dom && listed.call(data)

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
