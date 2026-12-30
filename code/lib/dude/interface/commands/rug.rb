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
        USAGE = 'Usage: dude rug [SECTION|global [cp|SECTION]]'
        UNREADABLE = 'cannot read the rug CLAUDE.md'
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
          else section(words)
          end
        end

        private

        def global(words)
          return copy if words == %w[cp]

          document(words, numbered: false)
        end

        def section(words)
          Terminal.abort USAGE if words == %w[cp]
          document(words, numbered: true)
        end

        def document(words, numbered:)
          answer do
            doc = Document.new(Source.new(REPO), MISSING, UNREADABLE, numbered:)
            doc.run(words)
          end
        end

        def copy = answer { RugCopy.new(Source.new(REPO), MISSING).run }

        def answer
          yield
        rescue Unreachable
          Terminal.abort 'GitHub does not answer'
        end
      end
    end
  end
end
