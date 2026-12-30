require_relative '../../github'
require_relative '../../terminal'
require_relative 'notes/document'
require_relative 'rug_copy'
require_relative 'rug_lines'

module Dude
  module Interface
    module Commands
      class Rug
        Document = Notes::Document
        Unreachable = Github::Unreachable
        REPO = 'limadelic/dude'
        MISSING = "no CLAUDE.md in #{REPO}"
        USAGE = 'Usage: dude rug [SECTION [cp N...]|global [cp|SECTION]]'
        UNREADABLE = 'cannot read the rug CLAUDE.md'
        PATHS = %w[CLAUDE.md .claude/CLAUDE.md].freeze
        Source = Struct.new(:repo) do
          def present? = !text.nil?

          def text
            @text = read unless defined?(@text)
            @text
          end

          def read
            text = PATHS.lazy.filter_map { Github.new.file(repo, _1) }.first
            text&.dup&.force_encoding('UTF-8')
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
          case words
          in [*title, 'cp', *numbers] then lines(title, numbers)
          else document(words, numbered: true)
          end
        end

        def document(words, numbered:)
          answer { rug_document(numbered:).run(words) }
        end

        def lines(title, numbers)
          Terminal.abort USAGE unless numbered?(title, numbers)
          answer { RugLines.new(rug_document).run(title, numbers.map(&:to_i)) }
        end

        def numbered?(title, numbers)
          digits = numbers.all? { _1.match?(/\A\d+\z/) }
          !title.empty? && !numbers.empty? && digits
        end

        def rug_document(numbered: false)
          Document.new(Source.new(REPO), MISSING, UNREADABLE, numbered:)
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
