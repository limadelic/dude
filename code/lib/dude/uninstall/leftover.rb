require_relative '../files'

module Dude
  class Uninstall
    class Leftover
      def initialize(home, notes)
        @home = home
        @notes = notes
      end

      def run(rows)
        names = children('dudes').reject { rows.key?(_1) }.map { "dudes/#{_1}" }
        names += children('silos').map { "silos/#{_1}" }
        names.reject { |rel| @notes.any? { _1.include?("#{rel} (") } }.sort
      end

      private

      def children(dir)
        path = File.join(@home, dir)
        Files.directory?(path) ? Files.children(path) : []
      end
    end
  end
end
