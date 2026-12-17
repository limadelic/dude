require 'json'
require_relative 'resolver'

module Dude
  module Local
    class Warnings
      QUOTE = /the human[^"\n]*"/
      RULINGS = /^## Rulings/
      FOREIGN = Regexp.union(RULINGS, QUOTE)
      MAX_LINES = 100
      MAX_CHARS = 500

      def initialize(input, claude)
        @resolver = Resolver.new(input, claude)
        @claude = claude
      end

      def call
        [
          scan(others, 'rulings outside own local', FOREIGN),
          scan(config, 'human quote in own config', QUOTE),
          size,
          fork_row,
          registry
        ].flatten
      end

      private

      def path
        @resolver.path
      end

      def home
        @resolver.home
      end

      def others
        locals.reject { |file| file == path }
      end

      def locals
        Dir.glob(File.join(home, 'CLAUDE.local*.md')) +
          Dir.glob(File.join(home, '.claude', 'silos', '*', 'CLAUDE.local*.md'))
      end

      def config
        Dir.glob(File.join(home, 'CLAUDE.md')) +
          Dir.glob(File.join(home, '.claude', 'agents', '*.md')) +
          Dir.glob(File.join(home, '.claude', 'skills', '**', 'SKILL.md'))
      end

      def scan(files, problem, pattern)
        files.flat_map do |file|
          File.readlines(file).each_with_index.filter_map do |line, index|
            "local: #{problem} #{file}:#{index + 1}" if line.match?(pattern)
          end
        end
      end

      def size
        return [] unless File.file?(path)

        lines = File.readlines(path)
        [too_many(lines), too_long(lines)].compact
      end

      def too_many(lines)
        return unless lines.size > MAX_LINES

        "local: over #{MAX_LINES} lines #{path}:#{MAX_LINES + 1}"
      end

      def too_long(lines)
        index = lines.index { |line| line.chomp.length > MAX_CHARS }
        "local: line over #{MAX_CHARS} chars #{path}:#{index + 1}" if index
      end

      def fork_row
        fork = @resolver.fork
        return [] if fork.nil? || @resolver.base.include?('.')
        return [] if @resolver.indexed(fork, @resolver.owner)

        ["local: no index row for #{fork} #{File.join(@resolver.owner, Resolver::ROOT)}:1"]
      end

      def registry
        file = File.join(@claude, 'locals.json')
        entry = registered(file)
        return [] if entry.nil? || File.expand_path(entry) == path

        ["local: locals.json differs #{file}:1"]
      end

      def registered(file)
        return unless File.file?(file)

        JSON.parse(File.read(file))[@resolver.name]
      rescue JSON::ParserError
        nil
      end
    end
  end
end
