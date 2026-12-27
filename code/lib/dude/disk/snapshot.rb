require_relative 'folders'

module Dude
  module Disk
    class Snapshot
      GB = 1024.0**2

      def initialize(folders = Folders.new)
        @folders = folders
      end

      def take
        start = Time.now
        sizes = folder_sizes
        totals = totals()
        time = (Time.now - start).round(1)
        {
          'at' => start.to_i, 'duration_s' => time,
          'sizes' => sizes, 'totals' => totals
        }
      end

      private

      def folder_sizes
        @folders.list.to_h { |path| [path, size(path)] }
      end

      def totals
        { 'claude' => size(@folders.home), 'tmp' => size(@folders.tmp) }
      end

      def size(path)
        out = IO.popen(['du', '-sk', path], err: File::NULL, &:read)
        (out.to_i / GB).round(3)
      end
    end
  end
end
