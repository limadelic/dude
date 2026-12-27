module Dude
  class Uninstall
    class Leftover
      def initialize(home, notes, dirs = Dir)
        @home = home
        @notes = notes
        @dirs = dirs
      end

      def run(rows)
        names = children('dudes').reject { rows.key?(_1) }.map { "dudes/#{_1}" }
        names += children('silos').map { "silos/#{_1}" }
        names.reject { |rel| @notes.any? { _1.include?("#{rel} (") } }.sort
      end

      private

      def children(dir)
        path = File.join(@home, dir)
        @dirs.exist?(path) ? @dirs.children(path) : []
      end
    end
  end
end
