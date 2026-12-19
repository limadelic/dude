module Dude
  module Silo
    class Keep
      def initialize(parentage, type, forks, silos, globs, sets, named)
        @parentage = parentage
        @predicates = [
          of_type(type), of_forks(forks), of_silos(silos),
          of_name(named, forks), *globs.map { |glob| of_glob(glob) },
          *sets.map { |set| of_set(set) }
        ].compact
      end

      def call(name)
        @predicates.all? { |predicate| predicate.call(name) }
      end

      private

      def of_type(type)
        (->(name) { @parentage.kind(name) == type } if type)
      end

      def of_forks(forks)
        (->(name) { @parentage.fork?(name) } if forks)
      end

      def of_silos(silos)
        (->(name) { silos.include?(name) } unless silos.empty?)
      end

      def of_name(named, forks)
        (->(name) { @parentage.named?(name, named, forks) } if named)
      end

      def of_glob(glob)
        ->(name) { File.fnmatch(glob, name) }
      end

      def of_set(set)
        ->(name) { set.include?(name) }
      end
    end
  end
end
