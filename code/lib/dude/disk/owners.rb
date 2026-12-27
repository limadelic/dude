module Dude
  module Disk
    class Owners
      ID = 8

      def initialize(dudes)
        @dudes = dudes
      end

      def of(path)
        id = File.basename(path)
        return '-' if id.size < ID

        name, = @dudes.find { |_, row| row['id'].to_s.start_with?(id) }
        name || '-'
      end
    end
  end
end
