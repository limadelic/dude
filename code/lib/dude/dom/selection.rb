require_relative 'branch'

module Dude
  module Dom
    class Selection
      def initialize(terms)
        @terms = terms.reject { |term| term.kind == 'doms' }
      end

      def keep?(name)
        @terms.all? { |term| hit?(term, name) != term.minus? }
      end

      private

      def hit?(term, name)
        return name == term.name if term.kind == 'dom'
        return Branch.fork_named?(name, term.name) if term.kind == 'fork'
        return Branch.fork?(name) if term.kind == 'forks'

        File.fnmatch(term.kind, name)
      end
    end
  end
end
