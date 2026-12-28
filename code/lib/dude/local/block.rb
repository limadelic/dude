require_relative 'resolver'
require_relative 'text'
require_relative 'tidy'

module Dude
  module Local
    def self.block(...) = Block.new(...)
    def self.block_class = Block
    def self.no_session(...) = Block.no_session(...)

    class Block
      def self.no_session = NO_SESSION

      PARENT = "Your parent's local is not yours."
      NO_SESSION = "run this in a dude's session, with ! in front"

      def self.missing(name) = "No local for #{name}: ask dude to add your row."

      def initialize(
        input, claude,
        resolver: Resolver.new(input, claude),
        text: Text,
        tidy: Tidy.new(input)
      )
        @resolver = resolver
        @text = text
        @tidy = tidy
      end

      def path
        @resolver.path
      end

      def writable?
        path && (@text.exist?(path) || dude_file?)
      end

      def header
        return unless @resolver.root
        return missing unless writable?

        sentence
      end

      private

      def sentence
        line = @resolver.fork ? forked : "#{head}."
        [line, @tidy.line(path)].compact.join(' ')
      end

      def forked = "#{head} (fork of #{@resolver.base}). #{PARENT}"

      def head = "Your local: #{path}#{state}"

      def state
        ' (missing, create it)' unless @text.exist?(path)
      end

      def dude_file?
        @resolver.dude_dir &&
          path == File.join(@resolver.dude_dir, Resolver::ROOT)
      end

      def missing
        return if @resolver.name.empty?

        self.class.missing(@resolver.name)
      end
    end
  end
end
