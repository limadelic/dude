require_relative '../silo/list'
require_relative 'branch'
require_relative 'store'

module Dude
  module Dom
    class List
      def initialize(
        store = Store.new,
        silos = Silo::List.new
      )
        @store = store
        @silos = silos
      end

      def call
        counts = @silos.counts
        doms = kept
        rows = doms.map { |dom| row(dom, counts[dom['name']], doms) }
        name_width, count_width = widths(rows)
        rows.map { |row| line(row, name_width, count_width) }.join("\n")
      end

      private

      def kept = @store.load

      def row(dom, count, doms)
        name = dom['name']
        parent = Store.parent(name)
        return [Store.emoji(dom), name, count.to_s] unless shown?(doms, parent)

        [branch(doms, name, parent), Branch.label(name), count.to_s]
      end

      def shown?(doms, name) = doms.any? { |dom| dom['name'] == name }

      def branch(doms, name, parent)
        siblings = doms.select { |dom| Store.parent(dom['name']) == parent }
        siblings.last['name'] == name ? '└─' : '├─'
      end

      def widths(rows)
        rows.transpose.drop(1).map { |column| column.map(&:size).max }
      end

      def line(row, name_width, count_width)
        emoji, name, count = row
        cells = [emoji, name.ljust(name_width), count.rjust(count_width)]
        cells.join(' ').lstrip
      end
    end
  end
end
