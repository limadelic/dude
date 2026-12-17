require 'shellwords'
require_relative 'resolver'
require_relative 'copy'
require_relative 'location'

module Dude
  module Local
    class Guard
      REDIRECT = />>?&?\|?(.*)\z/
      INPLACE = /\A-\w*i|\A--in-place|\Ainplace\z/
      LOCAL = /\ACLAUDE\.local.*\.md\z/
      ITEM = /'[^']*'|"(?:\\.|[^"\\])*"|\\.|(?<=>)[&|]|&(?=>)|[^;&|\n'"]/
      SEGMENT = /(?:#{ITEM})+/
      QUOTED_RUN = /'[^']*'|"(?:\\.|[^"\\])*"|\\./
      TOKEN = /'[^']*'|"(?:\\.|[^"\\])*"|(?:\\.|[^\s'"])+/
      WRITERS = %w[tee mv truncate ruby node python python3]
      EDITORS = %w[sed perl awk]
      SHELLS = %w[bash sh zsh]
      SCRIPT_FLAG = /\A-[a-z]*c[a-z]*\z/
      LEAD = /\A(?:\$\(|[({`])+/
      TAIL = /[)}`;]+\z/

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
        target = found.find { |path| location.real(path) != location.real(own) }
        "Blocked: you can only write your own local: #{own}. " \
          "Send the line to the silo that owns #{target}." if target
      end

      def targets
        paths
          .select { |path| LOCAL.match?(File.basename(path)) }
          .map { |path| location.expand(path) }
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
        if unbalanced?(command) && command.include?('CLAUDE.local')
          raise ArgumentError, 'unbalanced quote'
        end

        command.scan(SEGMENT).flat_map { |segment| segment_paths(segment) }
      end

      def unbalanced?(command)
        command.gsub(QUOTED_RUN, '').match?(/['"]/)
      end

      def segment_paths(segment)
        segment.scan(TOKEN)
          .slice_when { |_, token| LEAD.match?(token) }
          .flat_map { |group| command_paths(group) }
      end

      def command_paths(group)
        tokens = group.map { |token| token.sub(LEAD, '').sub(TAIL, '') }
          .reject(&:empty?)
        words = tokens.map { |token| unquote(token) }
        found = redirects(tokens) + nested(words)
        found + written(File.basename(words.first.to_s), words.drop(1))
      end

      def unquote(token)
        Shellwords.split(token).first.to_s
      rescue ArgumentError
        token
      end

      def redirects(tokens)
        tokens.each_index.filter_map do |index|
          rest = tokens[index][REDIRECT, 1] unless quoted?(tokens[index])
          redirect_target(rest, tokens[index + 1]) if rest
        end
      end

      def redirect_target(rest, following)
        target = rest.empty? ? following : rest
        unquote(target) if target
      end

      def quoted?(token)
        token.start_with?("'", '"')
      end

      def written(name, args)
        return args if WRITERS.include?(name)
        return Copy.new(args).targets if name == 'cp'
        return args.filter_map { |arg| arg[/\Aof=(.+)/, 1] } if name == 'dd'

        EDITORS.include?(name) && args.grep(INPLACE).any? ? args : []
      end

      def nested(words)
        return [] unless SHELLS.include?(File.basename(words.first.to_s))

        index = words.index { |word| SCRIPT_FLAG.match?(word) }
        index ? bash_paths(words[index + 1].to_s) : []
      end

      def location
        Location.new(@input['cwd'])
      end
    end
  end
end
