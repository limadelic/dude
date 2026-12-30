require_relative 'branch'

module Dude
  module Dudes
    module Dom
      class Selection
        def initialize(terms)
          @terms = terms.reject { |term| term.kind == 'doms' }
          @forks = @terms.any? { |term| fork_word?(term) }
        end

        def keep?(name)
          @terms.all? { |term| hit?(term, name) != term.minus? }
        end

        private

        def hit?(term, name)
          return name == term.name if term.kind == 'dom'
          return Branch.fork_named?(name, term.name) if term.kind == 'fork'
          return Branch.fork?(name) if term.kind == 'forks'

          glob?(term, name)
        end

        def glob?(term, name)
          return File.fnmatch(term.kind, name) unless @forks

          Branch.fork_named?(name, term.kind)
        end

        def fork_word?(term)
          !term.minus? && %w[forks fork].include?(term.kind)
        end
      end
    end
  end
end
