require 'json'
require_relative 'resolver'

module Dude
  module Local
    class Warnings
      QUOTE = /\A(?=.*the human)(?=.*"[^"\n]*")/
      MAX_LINES = 40
      MAX_CHARS = 500
      COMPACT = 'compact'
      MERGE = 'Merge rulings that say the same thing. ' \
              'Cut each ruling a later one replaces.'

      def initialize(input, claude)
        @input = input
        @resolver = Resolver.new(input, claude)
        @claude = claude
      end

      def call
        return [] unless home

        [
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

      def config
        Dir.glob(File.join(home, 'CLAUDE.md')) +
          Dir.glob(File.join(home, '.claude', 'agents', '*.md')) +
          Dir.glob(File.join(home, '.claude', 'skills', '**', 'SKILL.md'))
      end

      def scan(files, problem, pattern)
        files.flat_map do |file|
          read_lines(file).each_with_index.filter_map do |line, index|
            "local: #{problem} #{file}:#{index + 1}" if line.match?(pattern)
          end
        end
      end

      def size
        return [] unless path && File.file?(path)

        lines = read_lines(path)
        [too_many(lines), too_long(lines)].flatten.compact
      end

      def read_lines(file)
        File.readlines(file)
      rescue SystemCallError
        []
      end

      def too_many(lines)
        return [] if lines.size <= MAX_LINES

        head = "local: over cap: #{lines.size}/#{MAX_LINES}, " \
               "merge and cut #{path}"
        [head, *merge]
      end

      def merge
        @input['source'] == COMPACT ? [MERGE] : []
      end

      def too_long(lines)
        index = lines.index { |line| line.chomp.length > MAX_CHARS }
        "local: line over #{MAX_CHARS} chars #{path}:#{index + 1}" if index
      end

      def fork_row
        fork = @resolver.fork
        owner = @resolver.owner
        return [] if fork.nil? || owner.nil? || @resolver.base.include?('.')
        return [] if @resolver.indexed_key(owner)

        index_problem(fork, owner)
      end

      def index_problem(fork, owner)
        file = File.join(owner, Resolver::ROOT)
        key = @resolver.non_path_key(owner)
        return ["local: no index row for #{fork} #{file}:1"] unless key

        line = @resolver.line(key, owner)
        ["local: index row is not a path #{file}:#{line}"]
      end

      def registry
        file = File.join(@claude, 'locals.json')
        entry = registered(file)
        return [] if entry.nil? || File.expand_path(entry) == path

        ["local: locals.json differs #{file}:1"]
      end

      def registered(file)
        return unless File.file?(file)

        table = JSON.parse(File.read(file))
        table[@resolver.name] if table.is_a?(Hash)
      rescue JSON::ParserError, SystemCallError
        nil
      end
    end
  end
end
