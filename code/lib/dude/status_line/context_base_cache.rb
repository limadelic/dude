require 'json'
require 'fileutils'

module Dude
  module StatusLine
    class ContextBaseCache
      LIMIT = 50
      KEY = 'base'

      def base(session_id)
        entry = entries[session_id]
        entry[KEY] if valid?(entry)
      end

      def store(session_id, base)
        others = entries.except(session_id)
        write(recent(others.merge(session_id => { KEY => base })))
      rescue StandardError
        nil
      end

      def clear(session_id)
        write(entries.except(session_id))
      rescue StandardError
        nil
      end

      private

      def valid?(entry)
        entry.is_a?(Hash) && entry.keys == [KEY] && entry[KEY].is_a?(Integer)
      end

      def recent(data)
        data.to_a.last(LIMIT).to_h
      end

      def write(data)
        temp_path = path + ".tmp.#{$$}"

        FileUtils.mkdir_p(File.dirname(path))
        File.write(temp_path, JSON.generate(data))
        File.rename(temp_path, path)
      end

      def entries
        data = JSON.parse(File.read(path))
        data.is_a?(Hash) ? data : {}
      rescue StandardError
        {}
      end

      def path
        File.expand_path('~/.claude/dude/context_base.json')
      end
    end
  end
end
