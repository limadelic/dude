require_relative 'alert'

module Dude
  module Usage
    module Disk
      class Alerts
        FOLDER = 5.0
        TMP = 10.0
        GROWTH = {
          'hour' => [2.0, '1 hour'],
          'day' => [5.0, '24 hours'],
          'home' => [10.0, '24 hours']
        }.freeze

        def initialize(folders, snap, last, day)
          @folders = folders
          @snap = snap
          @last = last
          @day = day
        end

        def list
          all = @snap['sizes'].flat_map { |path, size| folder(path, size) }
          [*all, tmp, home].compact
        end

        private

        def folder(path, size)
          [
            big(path, size, FOLDER),
            grown('hour', path, size, @last),
            grown('day', path, size, @day)
          ]
        end

        def tmp = big(@folders.tmp, @snap['totals']['tmp'], TMP)

        def home
          return unless @day

          size = @snap['totals']['claude']
          growth = size - @day['totals']['claude']
          growth('day', @folders.home, size, growth, *GROWTH['home'])
        end

        def big(path, size, limit)
          return unless size > limit

          Alert.new('size', path, size, 0, "over #{limit} GB")
        end

        def grown(kind, path, size, old)
          return unless old

          growth = size - old['sizes'].fetch(path, 0)
          growth(kind, path, size, growth, *GROWTH[kind])
        end

        def growth(kind, path, size, growth, limit, span)
          return unless growth > limit

          Alert.new(
            kind, path, size, growth, "grew over #{limit} GB in #{span}"
          )
        end
      end
    end
  end
end
