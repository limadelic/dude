require 'json'
require_relative '../../files'
require_relative 'swap'

module Dude
  module Claude
    module Settings
      class SettingsFile
        MODE = 0o644

        def initialize(path, swap: Swap.new)
          @path = path
          @swap = swap
        end

        def read
          data = Files.data(text)
          data if data.is_a?(Hash)
        end

        def write(data)
          path = target
          @swap.write(path, "#{JSON.pretty_generate(data)}\n", mode_of(path))
        end

        def writable? = Files.writable?(@path)

        private

        def text
          Files.exist?(@path) ? Files.read(@path) : '{}'
        end

        def target
          Files.exist?(@path) ? Files.realpath(@path) : @path
        end

        def mode_of(path)
          Files.exist?(path) ? Files.stat(path).mode & 0o7777 : MODE
        end
      end
    end
  end
end
