require 'json'
require_relative '../files'
require_relative 'swap'

module Dude
  module Settings
    class SettingsFile
      MODE = 0o644

      def initialize(path, swap: Swap.new, files: Files)
        @path = path
        @swap = swap
        @files = files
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

      def writable? = @files.writable?(@path)

      private

      def text
        @files.exist?(@path) ? @files.read(@path) : '{}'
      end

      def target
        @files.exist?(@path) ? @files.realpath(@path) : @path
      end

      def mode_of(path)
        @files.exist?(path) ? @files.stat(path).mode & 0o7777 : MODE
      end
    end
  end
end
