require 'json'
require_relative 'swap'

module Dude
  module Settings
    class SettingsFile
      MODE = 0o644

      def initialize(path, swap: Swap.new)
        @path = path
        @swap = swap
      end

      def read
        data = JSON.parse(text)
        data if data.is_a?(Hash)
      rescue JSON::ParserError
        nil
      end

      def write(data)
        path = target
        @swap.write(path, "#{JSON.pretty_generate(data)}\n", mode_of(path))
      end

      private

      def text
        File.exist?(@path) ? File.read(@path) : '{}'
      end

      def target
        File.exist?(@path) ? File.realpath(@path) : @path
      end

      def mode_of(path)
        File.exist?(path) ? File.stat(path).mode & 0o7777 : MODE
      end
    end
  end
end
