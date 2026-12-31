require 'shellwords'
require_relative '../resolver'
require_relative 'command'
require_relative 'heredoc'
require_relative 'writes'
require_relative '../location'
require_relative 'refusal'
require_relative 'statements'
require_relative '../../minion/bash/unquoted'

module Dude
  module Local
    module Gate
      class Guard
        Unquoted = Minion::Bash::Unquoted
        PART = Unquoted::PART
        REDIRECT = />>?&?\|?(.*)\z/
        LOCAL = /\ACLAUDE\.local.*\.md\z/
        ITEM = /'[^']*'|"(?:\\.|[^"\\])*"|\\.|(?<=>)[&|]|&(?=>)|[^;&|\n'"]/
        SEGMENT = /(?:#{ITEM})+/
        QUOTED_RUN = /'[^']*'|"(?:\\.|[^"\\])*"|\\./
        TOKEN = /'[^']*'|"(?:\\.|[^"\\])*"|(?:\\.|[^\s'"])+/
        LOCAL_PATH = %r{[^\s'"(),]*CLAUDE\.local[^\s'"(),]*\.md(?![^\s'"(),])}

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
          text = uncommented(Heredoc.new(command).call)
          if unbalanced?(text) && text.include?('CLAUDE.local')
            raise ArgumentError, 'unbalanced quote'
          end

          Statements.new(text).call.flat_map { |part| paths_in(part) }
        end

        def uncommented(text)
          text.scan(PART).reject { it.start_with?('#') }.join
        end

        def paths_in(text)
          text.scan(SEGMENT).flat_map { |segment| part_paths(segment) }
        end

        def unbalanced?(command)
          command.gsub(QUOTED_RUN, '').match?(/['"]/)
        end

        def part_paths(segment)
          tokens = segment.scan(TOKEN).take_while { !it.start_with?('#') }
          command = Command.new(tokens.map { |token| unquote(token) }).call
          redirects(tokens) + nested(command) + run(command)
        end

        def run(command)
          name = File.basename(command.first.to_s)
          return bash_paths(command.drop(1).join(' ')) if name == 'eval'

          Writes.new(name, command.drop(1)).targets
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

        def nested(words)
          script = Writes.script(words)
          script ? bash_paths(script) : []
        end

        def location
          Location.new(@input['cwd'])
        end
      end
    end
  end
end
