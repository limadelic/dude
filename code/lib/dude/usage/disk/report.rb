module Dude
  module Usage
    module Disk
      class Report
        def self.row(name, size, change = nil)
          text = "#{name.ljust(4)}  #{format('%3d', size.round)} GB"
          return text unless change

          "#{text} #{format('%+3d', change.round)} GB"
        end

        def initialize(measured)
          @measured = measured
        end

        def lines
          changes = @measured.changes
          rows = @measured.sizes.map do |name, size|
            Report.row(name, size, changes[name])
          end
          [*rows, @measured.note].compact
        end
      end
    end
  end
end
