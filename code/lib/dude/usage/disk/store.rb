require 'json'
require_relative '../../dudes/roster/shape'
require_relative '../../env'
require_relative '../../files'

module Dude
  module Usage
    module Disk
      class Store
        Shape = Dudes::Roster::Shape

        LINES = 200

        def initialize(dir = File.join(Env.claude, 'dude'))
          @dir = dir
        end

        def state = read('disk.json')

        def dudes
          Shape.new(read('roster.json')).call.fetch('dudes', {})
        end

        def save(state) = replace('disk.json', JSON.pretty_generate(state))

        def log(lines)
          return if lines.empty?

          replace('disk.log', [*logged, *lines].last(LINES).join)
        end

        private

        def path(name) = File.join(@dir, name)

        def read(name)
          Files.data(Files.found(path(name))) || {}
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
end
