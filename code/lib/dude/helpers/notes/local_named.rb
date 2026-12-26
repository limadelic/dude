require_relative '../../document'
require_relative '../../homes'
require_relative '../../local/resolver'
require_relative '../selection'

module Dude
  module Helpers
    module Notes
      class LocalNamed
        def initialize(words, registry)
          @words = words
          @registry = registry
        end

        def call
          Selection.new(@words, @registry).dude_names.each { show(_1) }
        end

        private

        def show(name)
          path = Dude::Local::Resolver.path_of(name)
          missing = "no local at #{Homes.tilde(path)}"
          Dude::Document.new(path, missing, missing).run([])
        end
      end
    end
  end
end
