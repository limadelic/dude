require 'json'
require_relative '../dudes/roster/shape'

module Dude
  module Disk
    class Store
      LINES = 200

      def initialize(dir = File.join(Dir.home, '.claude', 'dude'))
        @dir = dir
      end

      def state = read('disk.json')

      def dudes
        Dudes::Roster::Shape.new(read('roster.json')).call.fetch('dudes', {})
      end

      def save(state) = replace('disk.json', JSON.pretty_generate(state))

      def log(lines)
        return if lines.empty?

        replace('disk.log', [*logged, *lines].last(LINES).join)
      end

      private

      def path(name) = File.join(@dir, name)

      def read(name)
        JSON.parse(File.read(path(name)))
      rescue Errno::ENOENT, JSON::ParserError
        {}
      end

      def logged
        File.readlines(path('disk.log'))
      rescue Errno::ENOENT
        []
      end

      def replace(name, text)
        temp = "#{path(name)}.#{Process.pid}.tmp"
        File.write(temp, text)
        File.rename(temp, path(name))
      end
    end
  end
end
