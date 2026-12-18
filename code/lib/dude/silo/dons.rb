require_relative '../dom/don_name'
require_relative '../dom/store'

module Dude
  module Silo
    class Dons
      INDENT = '  '
      FORK_MARK = ' ⑂ '

      def initialize(registry)
        @registry = registry
      end

      def don(dom)
        Dom::DonName.new(dom['name'], @registry).call
      end

      def lines(doms, rows, colors, name = nil)
        doms.select { |dom| name.nil? || dom['name'] == name }
          .filter_map { |dom| line(dom, rows, colors) }.join("\n")
      end

      def gone?(name, rows)
        @registry.roster.dig(name, 'type') == 'fork' &&
          rows.none? { |row| row['name'] == name }
      end

      def without_gone(roster, rows)
        roster.reject do |name, data|
          data['type'] == 'fork' && rows.none? { |row| row['name'] == name }
        end
      end

      def fork?(row)
        row['name'].include?(FORK_MARK)
      end

      private

      def line(dom, rows, colors)
        name = don(dom)
        return if gone?(name, rows)

        Dom::Store.header(dom, row(name, rows, colors))
      end

      def row(name, rows, colors)
        live = rows.find { |item| item['name'] == name }
        data = @registry.roster.fetch(name, {})
        colors.roster_line(name, data, live).delete_prefix(INDENT)
      end
    end
  end
end
