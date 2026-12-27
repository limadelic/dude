require 'json'
require_relative '../../transcript/dude_registry'

module Dude
  module Dudes
    module Talk
      class HomeFile
        LIMIT = 10_000
        LABELS = {
          'CLAUDE.md' => 'Your CLAUDE.md: %s',
          'CLAUDE.local.md' => 'Your local: %s. Your riley, todos and rules ' \
                               'go in it, and in no other CLAUDE.local.md.'
        }.freeze

        def initialize(
          path,
          registry = Transcript::DudeRegistry.path,
          files: File
        )
          @path = File.expand_path(path)
          @registry = registry
          @files = files
        end

        def call
          return unless @files.exist?(@path)
          return puts(stranger) unless home?

          puts(format(LABELS.fetch(File.basename(@path)), @path))
          puts(text)
        end

        private

        def home?
          folder = File.dirname(@path)
          rows.values.filter_map { |row| row['home'] }
            .any? { |home| File.expand_path(home) == folder }
        end

        def text
          return @files.read(@path) unless @files.size(@path) > LIMIT

          "Read #{@path} now, all of it, before you do anything else."
        end

        def stranger
          folder = File.dirname(@path)
          "not a dude of this machine: #{folder}; " \
            'open claude there and answer the trust prompt'
        end

        def rows
          JSON.parse(@files.read(@registry, encoding: Encoding::UTF_8))
            .fetch('silos', {})
        rescue Errno::ENOENT
          {}
        end
      end
    end
  end
end
