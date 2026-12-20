require_relative '../silo/list'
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
        rows = kept.map { |dom| row(dom, counts[dom['name']]) }
        widths = rows.transpose.drop(1).map { |column| column.map(&:size).max }
        name_width, count_width = widths
        rows.map { |row| line(row, name_width, count_width) }.join("\n")
      end

      private

      def kept = @store.load.select { |dom| @selection.keep?(dom['name']) }

      def row(dom, count)
        [Store.emoji(dom), dom['name'], count.to_s]
      end

      def line(row, name_width, count_width)
        emoji, name, count = row
        cells = [emoji, name.ljust(name_width), count.rjust(count_width)]
        cells.join(' ').lstrip
      end
    end
  end
end
