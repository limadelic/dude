require 'json'
require 'fileutils'
require_relative 'renamed_flags'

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

      def save(name, id, cwd, flags = nil, keep = {})
        row = { 'id' => id, 'cwd' => cwd, 'flags' => flags }.merge(keep).compact
        write(read.merge(name => row))
      end

      def delete(name)
        write(read.except(name))
      end

      def forget(name)
        delete(name) if read.key?(name)
      end

      def rename(names, homes, agents)
        return unless File.exist?(@path)

        rows = read.to_h do |name, row|
          renamed(name, row, names, homes, agents)
        end
        write(rows)
      end

      private

      def renamed(name, row, names, homes, agents)
        return [name, row] unless names.key?(name)

        [names[name], renamed_row(row, names[name], homes, agents)]
      end

      def renamed_row(row, new, homes, agents)
        return row unless row.key?('flags')

        flags = RenamedFlags.new(new, homes, agents).call(row['flags'])
        row.merge('flags' => flags)
      end

      def write(data)
        temp_path = "#{@path}.tmp.#{$$}"

        FileUtils.mkdir_p(File.dirname(@path))
        File.write(temp_path, JSON.generate(data))
        File.rename(temp_path, @path)
      end
    end
  end
end
