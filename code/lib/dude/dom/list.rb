require_relative '../transcript/silo_registry'
require_relative '../loops/agents'
require_relative 'assignment'
require_relative 'store'

module Dude
  module Dom
    class List
      def initialize(
        registry = Transcript::SiloRegistry.new,
        store = Store.new(registry),
        agents = Loops::Agents.new
      )
        @store = store
        @agents = agents
      end

      def call(rows = @agents.rows('--all'))
        doms = @store.load
        owners = owners(doms, rows)
        rows = doms.map { |dom| row(dom, owners.count(dom['name'])) }
        widths = widths(rows)
        rows.map { |cells| line(cells, widths) }.join("\n")
      end

      private

      def owners(doms, rows)
        assignment = Assignment.new(doms)
        rows.map { |row| assignment.dom_of(row) }
      end

      def widths(rows)
        aligned = rows.map { |cells| cells.first(3) }
        aligned.transpose.map { |column| column.map(&:size).max }
      end

      def row(dom, count)
        [dom['name'], dom['don'] || '-', count.to_s, dom['label']]
      end

      def line(cells, widths)
        columns = cells.first(3).zip(widths)
        aligned = columns.map { |cell, width| cell.ljust(width) }
        (aligned + cells.drop(3)).join('  ').rstrip
      end
    end
  end
end
