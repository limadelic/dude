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
        emoji = dom['label'].to_s.scan(Dom::Store::EMOJI).join
        "#{emoji} #{row(don(dom), rows, colors)}".strip
      end

      def row(name, rows, colors)
        live = rows.find { |item| item['name'] == name }
        return colors.paint(name, nil, '9').delete_prefix(INDENT) unless live

        colors.paint(name, live['sessionId']).delete_prefix(INDENT)
      end
    end
  end
end
