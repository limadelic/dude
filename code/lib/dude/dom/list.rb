require_relative '../silo/list'
require_relative 'branch'
require_relative 'selection'
require_relative 'store'

module Dude
  module Dom
    class List
      def initialize(
        store = Store.new,
        silos = Silo::List.new,
        selection = Selection.new([])
      )
        @store = store
        @silos = silos
        @selection = selection
      end

      def call
        counts = @silos.counts
        doms = kept
        rows = doms.map { |dom| row(dom, counts[dom['name']], doms) }
        name_width, count_width = widths(rows)
        rows.map { |row| line(row, name_width, count_width) }.join("\n")
      end

      private

      def kept
        picked = @store.load.select { |dom| @selection.keep?(dom['name']) }
        shown = picked.flat_map { |dom| [*header(dom, picked), dom] }
        shown.uniq { |dom| dom['name'] }
      end

      def header(dom, picked)
        parent = Store.parent(dom['name'])
        return [] if parent.nil? || shown?(picked, parent)

        [{ 'name' => parent, 'emoji' => Store.emoji(dom) }]
      end

      def row(dom, count, doms)
        name = dom['name']
        return [Store.emoji(dom), name, count.to_s] unless Branch.fork?(name)

        [branch(doms, name, Store.parent(name)), Branch.label(name), count.to_s]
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
