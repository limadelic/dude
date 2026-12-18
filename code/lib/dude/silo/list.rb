require_relative '../loops/agents'
require_relative '../dom/assignment'
require_relative '../dom/list'
require_relative '../dom/store'
require_relative '../transcript/silo_registry'

module Dude
  module Silo
    class List
      FORK_MARK = ' ⑂ '
      NO_DOM = '- no dom'
      UNMAPPED = '❔ no dom'

      def initialize(
        agents = Loops::Agents.new,
        store = Dom::Store.new,
        dom_list = Dom::List.new,
        registry = Transcript::SiloRegistry.new
      )
        @agents = agents
        @store = store
        @dom_list = dom_list
        @registry = registry
      end

      def call
        @registry.load
        doms = @store.load
        rows = @agents.rows('--all')
        placed = rows_by_dom(doms, unlisted(rows))
        blocks(doms, rows, placed).join("\n")
      end

      def solos
        rows = solo_rows(@agents.rows('--all'))
        doms = @store.load
        groups = rows_by_dom(doms, rows)
        (dom_blocks(doms, groups, rows) + no_dom_block(groups)).join("\n")
      end

      private

      def unlisted(rows)
        rows.reject { |row| fork?(row) || @registry.roster.key?(row['name']) }
      end

      def blocks(doms, rows, placed)
        names = rows.map { |row| row['name'] }
        headers = doms.to_h { |dom| [dom['name'], header(dom)] }
        unmapped = placed.key?(nil) ? [UNMAPPED, *bold_lines(placed[nil])] : []
        dom_order(doms, placed)
          .flat_map { |dom| dom_block(dom, headers, names, placed) } + unmapped
      end

      def header(dom)
        "#{dom['label'].to_s.scan(Dom::Store::EMOJI).join} #{dom['name']}".strip
      end

      def dom_order(doms, placed)
        listed = @registry.roster.values.reject { |d| d['type'] == 'fork' }
        listed.map { |d| d['dom'] } | doms.map { |d| d['name'] } & placed.keys
      end

      def dom_block(dom, headers, names, placed)
        live = placed.fetch(dom, [])
        [headers.fetch(dom, dom), *roster_lines(dom, names), *bold_lines(live)]
      end

      def roster_lines(dom, names)
        @registry.roster.filter_map do |name, data|
          next unless data['dom'] == dom && data['type'] != 'fork'

          names.include?(name) ? "  #{name}" : "  \e[9m#{name}\e[0m"
        end
      end

      def bold_lines(rows)
        rows.map { |row| "  \e[1m#{row['name']}\e[0m" }
      end

      def solo_rows(rows)
        rows.reject { |row| fork?(row) || forked?(row, rows) }
      end

      def forked?(row, rows)
        rows.any? { |other| fork?(other) && parent_of(other) == row['name'] }
      end

      def rows_by_dom(doms, rows)
        assignment = Dom::Assignment.new(doms)
        rows.group_by { |row| assignment.dom_of(row) }
      end

      def dom_blocks(doms, groups, rows)
        doms.zip(@dom_list.call(rows).split("\n")).flat_map do |dom, line|
          members = groups.fetch(dom['name'], [])
          next [] unless members.any?

          [line, *silo_lines(members)]
        end
      end

      def no_dom_block(groups)
        return [] unless groups.key?(nil)

        [NO_DOM, *silo_lines(groups[nil])]
      end

      def silo_lines(rows)
        rows.reject { |row| attached_fork?(row, rows) }
          .flat_map { |row| [line(row, 2), *fork_lines(row, rows)] }
      end

      def fork_lines(parent, rows)
        rows.select { |row| fork?(row) && parent_of(row) == parent['name'] }
          .map { |row| line(row, 4) }
      end

      def attached_fork?(row, rows)
        fork?(row) && rows.any? { |other| other['name'] == parent_of(row) }
      end

      def line(row, indent)
        state = row['state'] || row['status']
        ' ' * indent + [row['name'], state].compact.join('  ')
      end

      def fork?(row)
        row['name'].include?(FORK_MARK)
      end

      def parent_of(row)
        row['name'].split(FORK_MARK).first
      end
    end
  end
end
