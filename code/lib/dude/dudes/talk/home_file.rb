require 'json'
require_relative '../../transcript/dude_registry'
require_relative '../roster/shape'
require_relative '../../terminal'
require_relative '../../files'

module Dude
  module Dudes
    def self.home_file(...) = Talk.home_file(...)

    module Talk
      def self.home_file(...) = HomeFile.new(...)

      class HomeFile
        DudeRegistry = Transcript::DudeRegistry

        LIMIT = 10_000
        LABELS = {
          'CLAUDE.md' => 'Your CLAUDE.md: %s',
          'CLAUDE.local.md' => 'Your local: %s. Your riley, todos and rules ' \
                               'go in it, and in no other CLAUDE.local.md.'
        }.freeze

        def initialize(path, registry = DudeRegistry.path)
          @path = File.expand_path(path)
          @registry = registry
        end

        def call
          return unless Files.exist?(@path)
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
          return Files.read(@path) unless Files.size(@path) > LIMIT

          "Read #{@path} now, all of it, before you do anything else."
        end

        def stranger
          folder = File.dirname(@path)
          "not a dude of this machine: #{folder}; " \
            'open claude there and answer the trust prompt'
        end

        def rows
          text = Files.found(@registry, encoding: 'UTF-8')
          return {} unless text

          Roster.shape(JSON.parse(text)).call.fetch('dudes', {})
        end
      end
    end
  end
end
