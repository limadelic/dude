require_relative 'resolver'
require_relative '../files'
require_relative 'tidy'
require_relative '../dudes/no_dude'

module Dude
  module Local
    class Block
      ROOT = Resolver::ROOT
      NoDude = Dudes::NoDude

      PARENT = "Your parent's local is not yours."
      NO_SESSION = "run this in a dude's session, with ! in front"
      NO_FOLDER = 'no local here or above, start one with: dude edit KEY WORDS'

      def self.missing(name) = "No local for #{name}: ask dude to add your row."

      def self.no_session = raise(NoDude, NO_SESSION)

      def initialize(
        input, claude,
        resolver: Resolver.new(input, claude),
        tidy: Tidy.new(input)
      )
        @resolver = resolver
        @tidy = tidy
      end

      def path
        @resolver.path
      end

      def writable?
        path && (Files.exist?(path) || dude_file?)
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
        ' (missing, create it)' unless Files.exist?(path)
      end

      def dude_file?
        @resolver.dude_dir &&
          path == File.join(@resolver.dude_dir, ROOT)
      end

      def missing
        return if @resolver.name.empty?

        self.class.missing(@resolver.name)
      end
    end
  end
end
