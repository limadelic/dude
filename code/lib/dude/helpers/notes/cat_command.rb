require 'pathname'
require 'set'
require_relative '../../env'
require_relative '../../local/block'
require_relative '../../local/body'
require_relative '../../local/session'
require_relative '../../local/text'
require_relative '../caller_local'
require_relative '../../grammar/sentence'
require_relative 'section_command'
require_relative '../usage'
require_relative '../../terminal'
require_relative '../../files'

module Dude
  module Helpers
    module Notes
      class CatCommand
        include Usage

        FILES = %w[CLAUDE.md CLAUDE.local.md]
        SHAPES = [[Set.new(Dude::Local::Body.words)], []]

        def initialize(words, registry)
          @words = words.drop(1)
          @registry = registry
        end

        def call
          return section if @words.any?
          return chain unless own.row?

          own_local
        end

        private

        def section
          return usage unless section?

          SectionCommand.new(@words, @registry).call
        end

        def section?
          command = Dude::Grammar::Sentence.new(@words).command
          Dude::Local::Body.words.include?(command)
        end

        def own = @own ||= CallerLocal.new(@registry)

        def own_local
          name = own.name
          path = own.path
          Terminal.abort Dude::Local::Block.missing(name) unless path &&
            Files.exist?(path)

          Terminal.print Dude::Local::Text.read(path)
        end

        def chain
          files.uniq.select { |path| Files.file?(path) }.each do |path|
            Terminal.puts "Contents of #{path}:",
              Dude::Local::Text.read(path), ''
          end
        end

        def files
          [Dude::Local::Session.home, *folders].flat_map do |dir|
            FILES.map { |file| File.join(dir, file) }
          end
        end

        def folders = Pathname.new(Env.here).ascend.map(&:to_s).reverse
      end
    end
  end
end
