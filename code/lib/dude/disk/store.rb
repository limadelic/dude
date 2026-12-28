require 'json'
require_relative '../dudes/roster/shape'
require_relative '../env'
require_relative '../files'

module Dude
  module Disk
    class Store
      LINES = 200

      def initialize(dir = File.join(Env.claude, 'dude'))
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
        JSON.parse(Files.found(path(name)) || '{}')
      rescue JSON::ParserError
        {}
      end

      def logged
        Files.found(path('disk.log'))&.lines || []
      end

      def replace(name, text)
        Files.replace(path(name), text)
      end
    end
  end
end
