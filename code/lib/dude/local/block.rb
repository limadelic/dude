require_relative 'resolver'
require_relative '../silo/eli_argv'

module Dude
  module Local
    class Block
      PARENT = "Your parent's local is not yours."

      def initialize(input, claude, roster)
        @resolver = Resolver.new(input, claude)
        @roster = roster
      end

      def path
        @resolver.path
      end

      def argv
        Dude::Silo::EliArgv.new(@roster).call(@resolver.name, path)
      end

      def writable?
        path && (File.exist?(path) || silo_file?)
      end

      def header
        return unless @resolver.root
        return missing unless writable?

        sentence
      end

      private

      def sentence
        head = "Your local: #{path}#{state}"
        return "#{head}." unless @resolver.fork

        "#{head} (fork of #{@resolver.base}). #{PARENT}"
      end

      def state
        ' (missing, create it)' unless File.exist?(path)
      end

      def silo_file?
        @resolver.silo_dir &&
          path == File.join(@resolver.silo_dir, Resolver::ROOT)
      end

      def missing
        return if @resolver.name.empty?

        "No local for #{@resolver.name}: ask silo to add your row."
      end
    end
  end
end
