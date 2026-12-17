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
        widths = widths(rows)
        rows.map { |cells| line(cells, widths) }.join("\n")
      end

      private

      def widths(rows)
        aligned = rows.map { |cells| cells.first(3) }
        aligned.transpose.map { |column| column.map(&:size).max }
      end

      def row(name, dom)
        [name, dom['don'] || '-', silo_count(name).to_s, dom['label']]
      end

      def silo_count(name)
        @registry.roster.values.count { |silo| silo['dom'] == name }
      end

      def line(cells, widths)
        columns = cells.first(3).zip(widths)
        aligned = columns.map { |cell, width| cell.ljust(width) }
        (aligned + cells.drop(3)).join('  ').rstrip
      end
    end
  end
end
