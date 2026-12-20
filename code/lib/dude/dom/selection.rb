require_relative '../silo/parentage'

module Dude
  module Dom
    class Selection
      def initialize(terms)
        @terms = terms.reject { |term| term.kind == 'doms' }
        @parentage = Silo::Parentage.new({})
      end

      def keep?(name)
        @terms.all? { |term| hit?(term, name) != term.minus? }
      end

      private

      def hit?(term, name)
        return name == term.name if term.kind == 'dom'
        return @parentage.fork_named?(name, term.name) if term.kind == 'fork'
        return @parentage.fork?(name) if term.kind == 'forks'

        File.fnmatch(term.kind, name)
      end
    end
  end
end
