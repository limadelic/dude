module Dude
  module Silo
    class Keep
      def initialize(parentage, type, forks, silos, globs, sets, named, dom)
        @parentage = parentage
        @predicates = [
          of_type(type), of_forks(forks), of_silos(silos),
          of_name(named, forks), of_dom(dom),
          *globs.map { |glob| of_glob(glob) }, *sets.map { |set| of_set(set) }
        ].compact
      end

      def call(name, owner)
        @predicates.all? { |predicate| predicate.call(name, owner) }
      end

      private

      def of_type(type)
        (->(name, _owner) { @parentage.kind(name) == type } if type)
      end

      def of_forks(forks)
        (->(name, _owner) { @parentage.fork?(name) } if forks)
      end

      def of_silos(silos)
        (->(name, _owner) { silos.include?(name) } unless silos.empty?)
      end

      def of_name(named, forks)
        (->(name, _owner) { @parentage.named?(name, named, forks) } if named)
      end

      def of_dom(dom)
        (->(_name, owner) { owner == dom } if dom)
      end

      def of_glob(glob)
        ->(name, _owner) { File.fnmatch(glob, name) }
      end

      def of_set(set)
        ->(name, _owner) { set.include?(name) }
      end
    end
  end
end
