require 'json'
require_relative '../model_families'
require_relative 'line_parser'
require_relative 'whole_lines'

module Dude
  module Transcript
    class RequestCounter
      include LineParser
      include WholeLines

      KEEP = 16

      def advance(path, state = {})
        files = read_all(path, files_of(state))
        { 'files' => files, 'counts' => totals(files) }
      end

      private

      def read_all(path, saved)
        reads = paths_of(path).map do |file|
          [file, safe_read(file, saved[file])]
        end
        reads.to_h.compact
      end

      def files_of(state)
        files = state.is_a?(Hash) ? state['files'] : nil
        files.is_a?(Hash) ? files : {}
      end

      def paths_of(path)
        return [] unless path.is_a?(String) && File.file?(path)

        [path, *subagent_files(path)]
      end

      def subagent_files(path)
        session_id = File.basename(path, '.jsonl')
        dir = File.join(File.dirname(path), session_id, 'subagents')
        Dir.glob("#{dir}/agent-*.jsonl")
      end

      def safe_read(file, saved)
        read_file(file, saved)
      rescue SystemCallError
        nil
      end

      def read_file(file, saved)
        size = File.size(file)
        read_from(file, usable?(saved, size) ? saved : fresh, size)
      end

      def read_from(file, cur, size)
        each_whole_line(file, cur['offset'], size) do |line|
          cur = step(cur, line)
        end
        cur
      end

      def fresh = { 'offset' => 0, 'ids' => [], 'counts' => {} }

      def usable?(saved, size)
        saved.is_a?(Hash) && saved['offset'].is_a?(Integer) &&
          saved['offset'].between?(0, size) &&
          saved['ids'].is_a?(Array) && saved['ids'].all?(String) &&
          saved['counts'].is_a?(Hash) && saved['counts'].values.all?(Integer)
      end

      def step(cur, line)
        counted = count(cur, parse_line(line))
        counted.merge('offset' => cur['offset'] + line.bytesize)
      end

      def count(cur, parsed)
        family, id = identity(parsed)
        return cur unless family && !cur['ids'].include?(id)

        remember(cur, family, id)
      end

      def identity(parsed)
        message = parsed.is_a?(Hash) ? parsed['message'] : nil
        return [] unless message.is_a?(Hash) && message['id'].is_a?(String)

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

        Dude::ModelFamilies::ALL.map(&:first).find { |family| model.include?(family) }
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
