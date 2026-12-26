require_relative 'resolver'
require_relative 'section'
require_relative 'text'

module Dude
  module Local
    class Block
      PARENT = "Your parent's local is not yours."
      MERGE = 'Merge its New section into Todo and Rules, ' \
              'then remove the New section and its heading.'
      HEADING = 'New'

      def self.missing(name) = "No local for #{name}: ask dude to add your row."

      def initialize(input, claude)
        @resolver = Resolver.new(input, claude)
      end

      def path
        @resolver.path
      end

      def writable?
        path && (File.exist?(path) || dude_file?)
      end

      def header
        return unless @resolver.root
        return missing unless writable?

        sentence
      end

      private

      def sentence
        line = @resolver.fork ? forked : "#{head}."
        new_text? ? "#{line} #{MERGE}" : line
      end

      def forked = "#{head} (fork of #{@resolver.base}). #{PARENT}"

      def head = "Your local: #{path}#{state}"

      def new_text?
        lines = Text.read(path).lines
        body = lines[Section.new(lines, HEADING, '##').body]
        body.any? { |line| !line.strip.empty? }
      end

      def state
        ' (missing, create it)' unless File.exist?(path)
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
