require 'fileutils'
require 'json'
require 'tempfile'

module Dude
  module Settings
    class SettingsFile
      MODE = 0o644

      def initialize(path)
        @path = path
      end

      def read
        data = JSON.parse(text)
        data if data.is_a?(Hash)
      rescue JSON::ParserError
        nil
      end

      def write(data)
        replace(target, "#{JSON.pretty_generate(data)}\n")
      end

      private

      def text
        File.exist?(@path) ? File.read(@path) : '{}'
      end

      def target
        File.exist?(@path) ? File.realpath(@path) : @path
      end

      def replace(path, body)
        FileUtils.mkdir_p(File.dirname(path))
        Tempfile.create(['.settings', '.tmp'], File.dirname(path)) do |file|
          stage(file, body, mode_of(path))
          File.rename(file.path, path)
        end
      end

      def stage(file, body, mode)
        file.chmod(mode)
        file.binmode
        file.write(body)
        file.close
      end

      def mode_of(path)
        File.exist?(path) ? File.stat(path).mode & 0o7777 : MODE
      end
    end
  end
end
