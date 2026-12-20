require 'json'
require 'fileutils'

module Dude
  module StatusLine
    class ContextBaseCache
      LIMIT = 50

      def entry(transcript)
        entries[transcript]
      end

      def store(transcript, entry)
        current = entries
        return if current[transcript] == entry

        write(recent(current.except(transcript).merge(transcript => entry)))
      rescue StandardError
        nil
      end

      private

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
