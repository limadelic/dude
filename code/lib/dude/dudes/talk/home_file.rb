require 'json'
require_relative '../roster/reader'
require_relative '../roster/shape'
require_relative '../../terminal'
require_relative '../../files'
require_relative '../../env'

module Dude
  module Dudes
    module Talk
      class HomeFile
        Reader = Dudes::Roster::Reader
        Shape = Roster::Shape

        LIMIT = 10_000
        LABELS = {
          'CLAUDE.md' => 'Your CLAUDE.md: %s',
          'CLAUDE.local.md' => 'Your local: %s. Your riley, todos and rules ' \
                               'go in it, and in no other CLAUDE.local.md.'
        }.freeze

        def self.session
          JSON.parse(Terminal.read)['session_id']
        rescue StandardError
          nil
        end

        def initialize(path, registry = Reader.path,
          session = self.class.session)
          @path = File.expand_path(path)
          @registry = registry
          @session = session
        end

        def call
          return fork_file if fork?
          return unless Files.exist?(@path)
          return Terminal.puts(stranger) unless home?

          Terminal.puts(format(LABELS.fetch(File.basename(@path)), @path))
          Terminal.puts(text(@path))
        end

        private

        def fork?
          @session && Files.directory?(fork_folder)
        end

        def fork_file
          copy = File.join(fork_folder, File.basename(@path))
          Terminal.puts(text(copy)) if Files.exist?(copy)
        end

        def fork_folder = File.join(Env.forks, @session)

        def home?
          folder = File.dirname(@path)
          rows.values.filter_map { |row| row['home'] }
            .any? { |home| File.expand_path(home) == folder }
        end

        def text(file)
          return Files.read(file) unless Files.size(file) > LIMIT

          "Read #{file} now, all of it, before you do anything else."
        end

        def stranger
          folder = File.dirname(@path)
          "not a dude of this machine: #{folder}; " \
            'open claude there and answer the trust prompt'
        end

        def rows
          text = Files.found(@registry, encoding: 'UTF-8')
          return {} unless text

          Shape.new(JSON.parse(text)).call.fetch('dudes', {})
        end
      end
    end
  end
end
