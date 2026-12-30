require_relative '../../github'
require_relative '../../terminal'
require_relative 'notes/document'

module Dude
  module Interface
    module Commands
      class Rug
        Document = Notes::Document
        Unreachable = Github::Unreachable
        REPO = 'limadelic/dude'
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
          else Terminal.abort 'Usage: dude rug [global] [SECTION]'
          end
        end

        private

        def global(words)
          missing = "no CLAUDE.md in #{REPO}"
          unreadable = 'cannot read the rug CLAUDE.md'
          Document.new(Source.new(REPO), missing, unreadable).run(words)
        rescue Unreachable
          Terminal.abort 'GitHub does not answer'
        end
      end
    end
  end
end
