module Dude
  module Transcript
    module Tally
      class Cache
        INFINITY = 1 / 0.0

        def initialize(price_table)
          @price_table = price_table
          @files = {}
          @windows = {}
        end

        def add(window_name, record)
          return if record[:epoch] < window_start(window_name)
          return if seen?(window_name, record[:id])

          count(window_name, record)
        end

        def start_at(window_name, start_epoch)
          existing = window_start(window_name)
          reset_window(window_name, start_epoch) if existing != start_epoch
          @windows[window_name] ||= new_window(start_epoch)
        end

        def window_start(window_name)
          @windows.dig(window_name, :start) || INFINITY
        end

        def cost(window_name, session_id)
          @windows.dig(window_name, :costs, session_id) || 0
        end

        def session_ids
          @windows.each_value.flat_map { |window| window[:costs].keys }.uniq
        end

        def seen?(window_name, id)
          @windows.dig(window_name, :seen_ids)&.include?(id) || false
        end

        def mark_file(file_path, mtime, offset)
          @files[file_path] = [mtime, offset]
        end

        def file_state(file_path)
          @files[file_path]
        end

        def to_h
          {
            version: 2,
            files: @files.dup,
            windows: windows_dump
          }
        end

        def from_h(hash_data)
          return unless hash_data['version'] == 2

          @files = hash_data['files'].dup
          @windows = windows_load(hash_data['windows'])
        end

        private

        def count(window_name, record)
          window = @windows.fetch(window_name)
          cost = @price_table.cost(record[:model], record[:usage])
          session = record[:session]
          window[:costs][session] = (window[:costs][session] || 0) + cost
          window[:seen_ids].add(record[:id])
        end

        def new_window(start)
          { start: start, costs: {}, seen_ids: Set.new }
        end

        def reset_window(window_name, start_epoch)
          @windows[window_name] = new_window(start_epoch)
        end

        def windows_dump
          @windows.each_with_object({}) do |(name, data), acc|
            acc[name] = {
              start: data[:start],
              costs: data[:costs].dup,
              seen_ids: data[:seen_ids].to_a
            }
          end
        end

        def windows_load(windows_hash)
          windows_hash.each_with_object({}) do |(name, data), acc|
            acc[name] = {
              start: data['start'],
              costs: data['costs'],
              seen_ids: Set.new(data['seen_ids'])
            }
          end
        end
      end
    end
  end
end
