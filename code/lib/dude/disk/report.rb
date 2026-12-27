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

        [*rows(@measured.sizes.merge(@free)), @measured.note]
          .compact.join("\n")
      end

      private

      def rows(sizes)
        width = sizes.values.map { |size| size.to_s.size }.max
        sizes.map { |name, size| row(name, size.to_s.rjust(width)) }
      end

      def row(name, size) = "#{name.ljust(4)}  #{size} GB"
    end
  end
end
