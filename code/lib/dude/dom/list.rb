require_relative '../transcript/silo_registry'

module Dude
  module Dom
    class List
      def initialize(registry = Transcript::SiloRegistry.new)
        @registry = registry
      end

      def call
        @registry.load
        rows = @registry.doms.map { |name, dom| row(name, dom) }
        widths = rows.transpose.map { |column| column.map(&:size).max }
        rows.map { |cells| line(cells, widths) }.join("\n")
      end

      private

      def row(name, dom)
        [name, dom['label'], dom['don'] || '-', silo_count(name).to_s]
      end

      def silo_count(name)
        @registry.roster.values.count { |silo| silo['dom'] == name }
      end

      def line(cells, widths)
        padded = cells.zip(widths).map { |cell, width| cell.ljust(width) }
        padded.join('  ').rstrip
      end
    end
  end
end
