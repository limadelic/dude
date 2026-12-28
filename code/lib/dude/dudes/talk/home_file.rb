require 'json'
require_relative '../../transcript/dude_registry'
require_relative '../roster/shape'
require_relative '../../terminal'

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
          return Terminal.puts(stranger) unless home?

          Terminal.puts(format(LABELS.fetch(File.basename(@path)), @path))
          Terminal.puts(text)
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
          data = JSON.parse(@files.read(@registry, encoding: Encoding::UTF_8))
          Roster::Shape.new(data).call.fetch('dudes', {})
        rescue Errno::ENOENT
          {}
        end
      end
    end
  end
end
