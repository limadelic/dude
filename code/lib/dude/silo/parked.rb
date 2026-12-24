require 'json'
require 'fileutils'

module Dude
  module Silo
    class Parked
      DEFAULT_PATH = '~/.claude/dude/off.json'

      def initialize(path = nil)
        @path = path || File.expand_path(DEFAULT_PATH)
      end

      def read
        File.exist?(@path) ? JSON.load_file(@path) : {}
      end

      def save(name, id, cwd, flags = nil)
        row = { 'id' => id, 'cwd' => cwd, 'flags' => flags }.compact
        write(read.merge(name => row))
      end

      def delete(name)
        write(read.except(name))
      end

      def rename(names)
        return unless File.exist?(@path)

        write(read.to_h { |name, row| [names.fetch(name, name), row] })
      end

      private

      def write(data)
        temp_path = "#{@path}.tmp.#{$$}"

        FileUtils.mkdir_p(File.dirname(@path))
        File.write(temp_path, JSON.generate(data))
        File.rename(temp_path, @path)
      end
    end
  end
end
