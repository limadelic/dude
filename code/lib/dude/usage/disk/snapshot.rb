require_relative 'folders'
require_relative '../../shell'
require_relative '../../clock'

module Dude
  module Usage
    module Disk
      class Snapshot
        GB = 1024.0**2

        def initialize(folders = Folders.new)
          @folders = folders
        end

        def take(&show)
          start = Clock.now
          home = tree(@folders.home, 3, 'claude', show)
          tmp = tree(@folders.tmp, 1, 'tmp', show)
          record(start, home.merge(tmp))
        end

        private

        def tree(path, depth, key, show)
          walk(path, depth).tap { |all| show&.call(key, gb(all, path)) }
        end

        def record(start, all)
          {
            'at' => start.to_i, 'duration_s' => (Clock.now - start).round(1),
            'sizes' => sizes(all), 'totals' => totals(all)
          }
        end

        def sizes(all)
          @folders.list.to_h { |path| [path, gb(all, path)] }
        end

        def totals(all)
          { 'claude' => gb(all, @folders.home), 'tmp' => gb(all, @folders.tmp) }
        end

        def walk(path, depth)
          out, = Shell.capture3('du', '-k', '-d', depth.to_s, path)
          out.lines.to_h do |line|
            kb, name = line.chomp.split("\t", 2)
            [name, kb.to_i]
          end
        end

        def gb(kilobytes, path) = (kilobytes.fetch(path, 0) / GB).round(3)
      end
    end
  end
end
