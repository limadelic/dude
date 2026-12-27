require_relative 'free'
require_relative 'measured'

module Dude
  module Disk
    class Report
      def initialize(measured = Measured.load, free = Free.new)
        @measured = measured
        @free = { 'free' => free.size }
      end

      def to_s
        return ['no sizes yet', *rows(@free)].join("\n") unless @measured

        rows = rows(@measured.sizes.merge(@free), @measured.changes)
        [*rows, @measured.note].compact.join("\n")
      end

      private

      def rows(sizes, changes = {})
        sizes = column(sizes, '%d')
        changes = column(changes, '%+d')
        sizes.map { |name, size| "#{name.ljust(4)}#{size}#{changes[name]}" }
      end

      def column(numbers, sign)
        texts = numbers.transform_values { |number| format(sign, number) }
        width = texts.values.map(&:size).max
        texts.transform_values { |text| "  #{text.rjust(width)} GB" }
      end
    end
  end
end
