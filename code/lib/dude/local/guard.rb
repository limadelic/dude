require 'shellwords'
require_relative 'resolver'

module Dude
  module Local
    class Guard
      SEPARATOR = /;|&&|(?<!>)\|\|?|(?<!>)&(?!>)|\n/
      REDIRECT = />>?&?\|?(.*)\z/
      QUOTED = /(?<!\\)'[^']*'|(?<!\\)"[^"]*"/
      INPLACE = /\A-\w*i|\A--in-place|\Ainplace\z/
      LOCAL = /\ACLAUDE\.local.*\.md\z/
      RAW_WRITE = /(?:>>?|\b(?:tee|cp|mv)\b)([^;&|\n]*)/
      WORD = /[^\s'"`]+/
      WRITERS = %w[tee mv truncate ruby node python python3]
      EDITORS = %w[sed perl awk]

      def initialize(input, claude)
        @input = input
        @claude = claude
      end

      def refusal
        found = targets
        return if found.empty?

        blocked_by(found)
      rescue StandardError => error
        "Blocked: cannot resolve your local: #{error.message}"
      end

      private

      def blocked_by(found)
        own = Resolver.new(@input, @claude).path
        target = found.find { |path| real(path) != real(own) }
        "Blocked: you can only write your own local: #{own}. " \
          "Send the line to the silo that owns #{target}." if target
      end

      def targets
        paths
          .select { |path| LOCAL.match?(File.basename(path)) }
          .map { |path| expand(path) }
      end

      def paths
        tool = @input['tool_input']
        tool = {} unless tool.is_a?(Hash)
        case @input['tool_name']
        when 'Bash' then bash_paths(tool['command'].to_s)
        when 'Edit', 'Write', 'MultiEdit' then [tool['file_path']]
        when 'NotebookEdit' then [tool['notebook_path']]
        else []
        end.grep(String)
      end

      def bash_paths(command)
        unquoted(command).split(SEPARATOR).flat_map do |segment|
          segment_paths(words(segment))
        end + raw_paths(command)
      end

      def raw_paths(command)
        command.scan(RAW_WRITE).flatten.flat_map { |rest| rest.scan(WORD) }
      end

      def unquoted(command)
        command.gsub(QUOTED) { |quoted| quoted.delete('>') }
      end

      def segment_paths(tokens)
        redirects(tokens) + writes(tokens)
      end

      def words(segment)
        Shellwords.split(segment)
      rescue ArgumentError
        segment.split
      end

      def redirects(tokens)
        tokens.each_index.filter_map do |index|
          rest = tokens[index][REDIRECT, 1]
          next unless rest

          rest.empty? ? tokens[index + 1] : rest
        end
      end

      def writes(tokens)
        written(File.basename(tokens.first.to_s), tokens.drop(1))
      end

      def written(name, args)
        return args if WRITERS.include?(name)
        return args.last(1) if name == 'cp'
        return args.filter_map { |arg| arg[/\Aof=(.+)/, 1] } if name == 'dd'

        EDITORS.include?(name) && args.grep(INPLACE).any? ? args : []
      end

      def expand(path)
        home = Dir.home
        File.expand_path(expanded(path, home), @input['cwd'])
      end

      def expanded(path, home)
        path.sub(/\A~(?=\/|\z)/, home).gsub(/\$(?:\{HOME\}|HOME)/, home)
      end

      def real(path)
        return File.realpath(path) if File.exist?(path)

        File.join(File.realpath(File.dirname(path)), File.basename(path))
      rescue Errno::ENOENT
        path
      end
    end
  end
end
