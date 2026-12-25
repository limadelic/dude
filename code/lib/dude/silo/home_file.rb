require 'json'
require_relative '../transcript/silo_registry'

module Dude
  module Silo
    class HomeFile
      LIMIT = 10_000

      def initialize(path, registry = Transcript::SiloRegistry.path)
        @path = File.expand_path(path)
        @registry = registry
      end

      def call
        return unless File.exist?(@path)
        return puts(stranger) unless home?

        puts(text)
      end

      private

      def home?
        folder = File.dirname(@path)
        rows.values.filter_map { |row| row['home'] }
          .any? { |home| File.expand_path(home) == folder }
      end

      def text
        return File.read(@path) unless File.size(@path) > LIMIT

        "Read #{@path} now, all of it, before you do anything else."
      end

      def stranger
        folder = File.dirname(@path)
        "not a dude of this machine: #{folder}; " \
          'open claude there and answer the trust prompt'
      end

      def rows
        JSON.load_file(@registry).fetch('silos', {})
      rescue Errno::ENOENT
        {}
      end
    end
  end
end
