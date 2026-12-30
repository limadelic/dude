require_relative '../../texts/document'
require_relative '../../env'
require_relative '../../local/resolver'
require_relative '../../interface/target/selection'

module Dude
  module Helpers
    module Notes
      class LocalNamed
        Selection = Interface::Target::Selection
        include Texts
        Resolver = Local::Resolver

        def initialize(words, registry)
          @words = words
          @registry = registry
        end

        def call
          Selection.new(@words, @registry).dude_names.each { show(_1) }
        end

        private

        def show(name)
          path = Resolver.path_of(name)
          missing = "no local at #{Env.tilde(path)}"
          Document.new(path, missing, missing).run([])
        end
      end
    end
  end
end
