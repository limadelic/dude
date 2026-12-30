require 'json'
require_relative '../../files'

module Dude
  module Claude
    module Transcript
      class PermissionMode
        CHUNK = 65_536

        def initialize(path)
          @path = path
        end

        def call
          Files.open(@path, 'rb') { |file| last(file) }
        rescue SystemCallError
          nil
        end

        private

        def last(file, rest = ''.b)
          starts(file.size).reverse_each do |start|
            mode, rest = block(file, start, rest)
            return mode if mode
          end
          mode_of(rest)
        end

        def block(file, start, rest)
          lines = (chunk(file, start) + rest).split("\n", -1)
          [found(lines.drop(1)), lines.first]
        end

        def starts(size)
          (0...size).step(CHUNK).to_a
        end

        def chunk(file, start)
          file.seek(start)
          file.read(CHUNK)
        end

        def found(lines)
          lines.reverse_each.lazy.filter_map { mode_of(_1) }.first
        end

        def mode_of(line)
          row = Files.data(line)
          row['permissionMode'] if row.is_a?(Hash)
        end
      end
    end
  end
end
