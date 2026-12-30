require_relative '../../github'
require_relative '../../terminal'
require_relative 'notes/document'
require_relative 'rug_copy'

module Dude
  module Interface
    module Commands
      class Rug
        Document = Notes::Document
        Unreachable = Github::Unreachable
        REPO = 'limadelic/dude'
        MISSING = "no CLAUDE.md in #{REPO}"
        PATHS = %w[CLAUDE.md .claude/CLAUDE.md].freeze
        Source = Struct.new(:repo) do
          def present? = !text.nil?

          def text
            @text = read unless defined?(@text)
            @text
          end

          def read
            PATHS.lazy.filter_map { Github.new.file(repo, _1) }.first&.b
          end
        end

        def run(words)
          case words
          in [] then Terminal.puts "rug: #{REPO}"
          in ['global', *rest] then global(rest)
          else Terminal.abort 'Usage: dude rug [global [cp|SECTION]]'
          end
        end

        private

        def global(words)
          return copy if words == %w[cp]

          unreadable = 'cannot read the rug CLAUDE.md'
          Document.new(Source.new(REPO), MISSING, unreadable).run(words)
        rescue Unreachable
          Terminal.abort 'GitHub does not answer'
        end

        def copy = RugCopy.new(Source.new(REPO), MISSING).run
      end
    end
  end
end
