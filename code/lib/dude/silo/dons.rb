require_relative '../dom/don_name'
require_relative '../dom/store'

module Dude
  module Silo
    class Dons
      INDENT = '  '

      def initialize(registry)
        @registry = registry
      end

      def don(dom)
        Dom::DonName.new(dom['name'], dom['label'], @registry).call
      end

      def lines(doms, rows, colors)
        doms.map { |dom| line(dom, rows, colors) }.join("\n")
      end

      private

      def line(dom, rows, colors)
        "#{Dom::Store.emoji(dom)} #{row(don(dom), rows, colors)}".strip
      end

      def row(name, rows, colors)
        live = rows.find { |item| item['name'] == name }
        data = @registry.roster.fetch(name, {})
        colors.roster_line(name, data, live).delete_prefix(INDENT)
      end
    end
  end
end
