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
        lines(doms, rows).join("\n")
      end

      private

      def lines(doms, rows)
        name_width, count_width = widths(rows)
        doms.zip(rows).map do |dom, row|
          Store.struck(dom, line(row, name_width, count_width))
        end
      end

      def kept
        all = @store.load
        picked = all.select { |dom| @selection.keep?(dom['name']) }
        shown = picked.flat_map { |dom| [*header(dom, all, picked), dom] }
        shown.uniq { |dom| dom['name'] }
      end

      def header(dom, all, picked)
        parent = Store.parent(dom['name'])
        return [] if parent.nil? || shown?(picked, parent)

        owner = all.find { |entry| entry['name'] == parent }
        header = {
          'name' => parent,
          'emoji' => Store.emoji(owner),
          'removed' => removed?(all, parent)
        }
        [header]
      end

      def removed?(all, name)
        all.any? { |dom| dom['name'] == name && dom['removed'] }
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
