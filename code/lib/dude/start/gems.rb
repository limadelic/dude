require_relative '../env'

module Dude
  module Start
    module Gems
      extend self

      GEMSPEC = Env::GEMSPEC
      Specification = Gem::Specification

      def ruby = Gem.ruby

      def bin = Gem.bindir

      def version
        loaded = Gem.loaded_specs['duder']
        (loaded || Specification.load(GEMSPEC)).version.to_s
      end
    end
  end
end
