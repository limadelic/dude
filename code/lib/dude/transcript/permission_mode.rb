require 'json'

module Dude
  module Transcript
    class PermissionMode
      CHUNK = 65_536

      def initialize(path)
        @path = path
      end

      def call
        File.open(@path, 'rb') { |file| last(file, file.size) }
      rescue SystemCallError
        nil
      end

      private

      def last(file, pos, rest = ''.b)
        return mode_of(rest) if pos.zero?

        size = [CHUNK, pos].min
        file.seek(pos - size)
        lines = (file.read(size) + rest).split("\n", -1)
        found(lines.drop(1)) || last(file, pos - size, lines.first)
      end

      def found(lines)
        lines.reverse_each.lazy.filter_map { mode_of(_1) }.first
      end

      def mode_of(line)
        row = JSON.parse(line.force_encoding(Encoding::UTF_8))
        row['permissionMode'] if row.is_a?(Hash)
      rescue JSON::ParserError
        nil
      end
    end
  end
end
