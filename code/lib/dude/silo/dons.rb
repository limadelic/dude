require_relative '../dom/don_name'
require_relative '../dom/store'
require_relative 'parentage'

module Dude
  module Silo
    class Dons
      INDENT = '  '

      def initialize(registry)
        @registry = registry
      end

      def don(dom)
        Dom::DonName.new(dom['name'], @registry).call
      end

      def lines(doms, rows, colors, name, without_forks)
        doms.select { |dom| name.nil? || dom['name'] == name }
          .reject { |dom| without_forks && fork?(don(dom)) }
          .filter_map { |dom| line(dom, rows, colors) }.join("\n")
      end

      def gone?(roster, name, rows)
        roster.key?(name) && Parentage.new(roster).fork?(name) &&
          rows.none? { |row| row['name'] == name }
      end

      private

      def fork?(name) = Parentage.new(@registry.roster).fork?(name)

      def line(dom, rows, colors)
        name = don(dom)
        return if @registry.removed.include?(name)
        return if gone?(@registry.roster, name, rows)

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
