module Dude
  class Uninstall
    class Leftover
      def initialize(home, notes, files)
        @home = home
        @notes = notes
        @files = files
      end

      def run(rows)
        names = children('dudes').reject { rows.key?(_1) }.map { "dudes/#{_1}" }
        names += children('silos').map { "silos/#{_1}" }
        names.reject { |rel| @notes.any? { _1.include?("#{rel} (") } }.sort
      end

      private

      def children(dir)
        path = File.join(@home, dir)
        @files.directory?(path) ? @files.children(path) : []
      end
    end
  end
end
