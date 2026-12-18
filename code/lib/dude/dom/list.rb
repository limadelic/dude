require_relative '../silo/list'
require_relative 'store'

module Dude
  module Dom
    class List
      def initialize(store = Store.new, silos = Silo::List.new)
        @store = store
        @silos = silos
      end

      def call
        counts = @silos.counts
        rows = @store.load.map { |dom| row(dom, counts[dom['name']]) }
        widths = rows.transpose.drop(1).map { |column| column.map(&:size).max }
        name_width, count_width = widths
        rows.map { |row| line(row, name_width, count_width) }.join("\n")
      end

      private

      def row(dom, count)
        [emoji(dom), dom['name'], count.to_s]
      end

      def emoji(dom)
        dom['label'].to_s.scan(Store::EMOJI).join
      end

      def line(row, name_width, count_width)
        emoji, name, count = row
        cells = [emoji, name.ljust(name_width), count.rjust(count_width)]
        cells.join(' ').lstrip
      end
    end
  end
end
