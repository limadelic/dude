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

        def initialize(path, registry = Transcript::DudeRegistry.path)
          @path = File.expand_path(path)
          @registry = registry
        end

        def call
          return unless File.exist?(@path)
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
end
