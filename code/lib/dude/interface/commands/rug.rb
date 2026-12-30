require_relative '../../github'
require_relative '../../terminal'
require_relative 'notes/document'
require_relative 'rug_copy'
require_relative 'rug_lines'
require_relative '../../local/body'
require_relative '../../local/block'
require_relative '../../local/caller_local'
require_relative '../registry'

module Dude
  module Interface
    module Commands
      class Rug
        Document = Notes::Document
        Unreachable = Github::Unreachable
        Body = Local::Body
        Block = Local::Block
        CallerLocal = Local::CallerLocal
        LOADED = Registry::LOADED
        NO_FOLDER = Block::NO_FOLDER
        REPO = 'limadelic/dude'
        MISSING = "no CLAUDE.md in #{REPO}"
        USAGE = 'Usage: dude rug [global] SECTION cp [N...] [local SECTION]'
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
          return cp(words) if cp?(words)

          document(words, numbered: false)
        end

        def section(words)
          return cp(words) if cp?(words)

          document(words, numbered: true)
        end

        def cp?(words) = words.include?('cp')

        def document(words, numbered:)
          answer { rug_document(numbered:).run(words) }
        end

        def cp(words)
          case words
          in [*title, 'cp', *rest] then lines(title, rest)
          end
        end

        def lines(title, rest)
          case rest
          in [*numbers, 'local', *name] then to_local(title, numbers, name)
          else to_global(title, rest)
          end
        end

        def to_global(title, numbers)
          Terminal.abort USAGE unless numbered?(title, numbers)
          answer { RugLines.new(rug_document).run(title, numbers.map(&:to_i)) }
        end

        def to_local(title, numbers, name)
          Terminal.abort USAGE unless numbered?(title, numbers)
          to = { section: local_title(name), file: local_file }
          answer do
            RugLines.new(rug_document, **to).run(title, numbers.map(&:to_i))
          end
        end

        def local_title(name)
          title = Body.heading(name.join(' '))
          Terminal.abort USAGE if title.nil? || title == 'Riley'
          title
        end

        def local_file
          own = CallerLocal.new(LOADED)
          own.path || Terminal.abort(no_local(own))
        end

        def no_local(own)
          own.name ? Block.missing(own.name) : NO_FOLDER
        end

        def numbered?(title, numbers)
          !title.empty? && numbers.all? { _1.match?(/\A\d+\z/) }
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
