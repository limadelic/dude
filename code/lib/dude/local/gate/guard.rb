require 'shellwords'
require_relative '../resolver'
require_relative 'command'
require_relative 'copy'
require_relative '../location'
require_relative 'refusal'
require_relative 'statements'

module Dude
  module Local
    def self.guard(...) = Gate.guard(...)

    module Gate
      def self.guard(...) = Guard.new(...)

      class Guard
        REDIRECT = />>?&?\|?(.*)\z/
        INPLACE = /\A-\w*i|\A--in-place|\Ainplace\z/
        LOCAL = /\ACLAUDE\.local.*\.md\z/
        ITEM = /'[^']*'|"(?:\\.|[^"\\])*"|\\.|(?<=>)[&|]|&(?=>)|[^;&|\n'"]/
        SEGMENT = /(?:#{ITEM})+/
        QUOTED_RUN = /'[^']*'|"(?:\\.|[^"\\])*"|\\./
        TOKEN = /'[^']*'|"(?:\\.|[^"\\])*"|(?:\\.|[^\s'"])+/
        WRITERS = %w[tee mv truncate ruby node python python3]
        LOCAL_PATH = %r{[^\s'"(),]*CLAUDE\.local[^\s'"(),]*\.md(?![^\s'"(),])}
        EDITORS = %w[sed perl awk]
        SHELLS = %w[bash sh zsh]
        SCRIPT_FLAG = /\A-[a-z]*c[a-z]*\z/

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
          target = found.find do |path|
            own.nil? || location.real(path) != location.real(own)
          end
          Refusal.new(own, target).text if target
        end

        def targets
          paths
            .select { |path| LOCAL.match?(File.basename(path)) }
            .map { |path| location.expand(path) }
        end

        def paths
          case @input['tool_name']
          when 'Bash' then local_paths(tool['command'].to_s)
          when 'Edit', 'Write', 'MultiEdit' then [tool['file_path']]
          when 'NotebookEdit' then [tool['notebook_path']]
          else []
          end.grep(String)
        end

        def tool = @input['tool_input'].then { it.is_a?(Hash) ? it : {} }

        def local_paths(command)
          bash_paths(command).flat_map { |path| path.scan(LOCAL_PATH) }
        end

        def bash_paths(command)
          if unbalanced?(command) && command.include?('CLAUDE.local')
            raise ArgumentError, 'unbalanced quote'
          end

          Statements.new(command).call.flat_map { |text| paths_in(text) }
        end

        def paths_in(text)
          text.scan(SEGMENT).flat_map { |segment| part_paths(segment) }
        end

        def unbalanced?(command)
          command.gsub(QUOTED_RUN, '').match?(/['"]/)
        end

        def part_paths(segment)
          tokens = segment.scan(TOKEN)
          command = Command.new(tokens.map { |token| unquote(token) }).call
          redirects(tokens) + nested(command) + run(command)
        end

        def run(command)
          name = File.basename(command.first.to_s)
          return bash_paths(command.drop(1).join(' ')) if name == 'eval'

          written(name, command.drop(1))
        end

        def unquote(token)
          Shellwords.split(token).first.to_s
        end

        def redirects(tokens)
          tokens.each_index.filter_map do |index|
            token = tokens[index]
            rest = token[REDIRECT, 1] unless token.start_with?("'", '"')
            target_of(rest, tokens[index + 1]) if rest
          end
        end

        def target_of(rest, following)
          target = rest.empty? ? following : rest
          unquote(target) if target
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
end
