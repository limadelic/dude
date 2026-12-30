require_relative 'github'

module Dude
  module Interface
    module Commands
      class Rug
        Source = Struct.new(:repo) do
          def present? = !text.nil?

          def text
            @text = read unless defined?(@text)
            @text
          end

          def read
            paths = %w[CLAUDE.md .claude/CLAUDE.md]
            text = paths.lazy.filter_map { Github.new.file(repo, _1) }.first
            text&.dup&.force_encoding('UTF-8')
          end
        end
      end
    end
  end
end
