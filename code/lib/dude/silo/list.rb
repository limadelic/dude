require_relative '../loops/agents'
require_relative '../dom/assignment'
require_relative '../dom/list'
require_relative '../dom/store'

module Dude
  module Silo
    class List
      FORK_MARK = ' ⑂ '
      NO_DOM = '- no dom'

      def initialize(
        agents = Loops::Agents.new,
        store = Dom::Store.new,
        dom_list = Dom::List.new
      )
        @agents = agents
        @store = store
        @dom_list = dom_list
      end

      def call
        doms = @store.load
        rows = @agents.rows('--all')
        groups = rows_by_dom(doms, rows)
        (dom_blocks(doms, groups, rows) + no_dom_block(groups)).join("\n")
      end

      private

      def rows_by_dom(doms, rows)
        assignment = Dom::Assignment.new(doms)
        rows.group_by { |row| assignment.dom_of(row) }
      end

      def dom_lines(rows)
        @dom_list.call(rows).lines.map(&:chomp)
      end

      def dom_blocks(doms, groups, rows)
        doms.zip(dom_lines(rows)).flat_map do |dom, line|
          [line, *silo_lines(groups.fetch(dom['name'], []))]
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
        ' ' * indent + [row['name'], state(row)].compact.join('  ')
      end

      def state(row)
        row['state'] || row['status']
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
