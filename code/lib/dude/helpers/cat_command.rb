require 'pathname'
require 'set'
require_relative '../local/block'
require_relative '../local/body'
require_relative '../local/resolver'
require_relative '../local/session'
require_relative '../local/text'
require_relative 'section_command'

module Dude
  module Helpers
    class CatCommand
      FILES = %w[CLAUDE.md CLAUDE.local.md]
      SHAPES = [[Set.new(Dude::Local::Body::HEADINGS.keys)], []]

      def initialize(words, registry)
        @words = words.drop_while { |word| word != 'cat' }.drop(1)
        @registry = registry
      end

      def call
        return SectionCommand.new(@words, @registry).call if @words.any?
        return chain unless roster[name]

        own_local
      end

      private

      def name
        @name ||= Dude::Local::Session.current.name
      end

      def roster = @registry.roster

      def own_local
        path = Dude::Local::Resolver.path_of(name)
        return missing unless path && File.exist?(path)

        print Dude::Local::Text.read(path)
      end

      def missing
        puts Dude::Local::Block.missing(name)
        exit 1
      end

      def chain
        files.uniq.select { |path| File.file?(path) }.each do |path|
          puts "Contents of #{path}:", Dude::Local::Text.read(path), ''
        end
      end

      def files
        [Dude::Local::Session.home, *folders].flat_map do |dir|
          FILES.map { |file| File.join(dir, file) }
        end
      end

      def folders = Pathname.new(Dir.pwd).ascend.map(&:to_s).reverse
    end
  end
end
