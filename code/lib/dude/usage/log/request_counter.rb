require 'json'
require_relative '../model_families'
require_relative 'line_parser'
require_relative 'disk'

module Dude
  module Usage
    module Log
      class RequestCounter
        include LineParser
        include ModelFamilies

        KEEP = 16
        BUDGET = 32 << 20

        def initialize(budget = BUDGET, disk: Disk.new)
          @budget = budget
          @disk = disk
        end

        def advance(path, state)
          files = read_all(path, files_of(state))
          { 'files' => files, 'counts' => totals(files) }
        end

        private

        def read_all(path, saved)
          left = @budget
          paths_of(path).each_with_object({}) do |file, files|
            cur, left = safe_read(file, saved[file], left)
            files[file] = cur if cur
          end
        end

        def files_of(state)
          files = state['files']
          files.is_a?(Hash) ? files : {}
        end

        def paths_of(path)
          return [] unless path.is_a?(String) && @disk.file?(path)

          [path, *sub_files(path)]
        end

        def sub_files(path)
          session_id = File.basename(path, '.jsonl')
          dir = File.join(File.dirname(path), session_id, 'subagents')
          @disk.glob("#{dir}/agent-*.jsonl")
        end

        def safe_read(file, saved, left)
          read_file(file, saved, left)
        rescue SystemCallError
          [nil, left]
        end

        def read_file(file, saved, left)
          size = @disk.size(file)
          cur = usable?(saved, size) ? saved : fresh
          read_from(file, cur, size, left)
        end

        def read_from(file, cur, size, left)
          from = cur['offset']
          @disk.read_lines(file, from, [size, from + left].min).each do |line|
            cur = step(cur, line)
          end
          [cur, left - (cur['offset'] - from)]
        end

        def fresh = { 'offset' => 0, 'ids' => [], 'counts' => {} }

        def usable?(saved, size)
          saved.is_a?(Hash) && saved['offset'].between?(0, size) &&
            saved['ids'].is_a?(Array) && saved['counts'].is_a?(Hash)
        end

        def step(cur, line)
          counted = count(cur, request_of(line))
          counted.merge('offset' => cur['offset'] + line.bytesize)
        end

        def request_of(line)
          parse_line(line) if line.include?('"model"') && line.include?('"id"')
        end

        def count(cur, parsed)
          family, id = identity(parsed)
          return cur unless family && !cur['ids'].include?(id)

          remember(cur, family, id)
        end

        def identity(parsed)
          message = parsed.is_a?(Hash) ? parsed['message'] : nil
          return [] unless message.is_a?(Hash) && message['id']

          [family_of(message['model']), message['id']]
        end

        def remember(cur, family, id)
          total = cur['counts'].fetch(family, 0) + 1
          cur.merge(
            'ids' => (cur['ids'] + [id]).last(KEEP),
            'counts' => cur['counts'].merge(family => total)
          )
        end

        def family_of(model)
          return unless model.is_a?(String)

          ALL
            .map(&:first).find { model.include?(_1) }
        end

        def totals(files)
          files.each_value.with_object({}) do |file, sum|
            file['counts'].each do |family, n|
              sum[family] = sum.fetch(family, 0) + n
            end
          end
        end
      end
    end
  end
end
