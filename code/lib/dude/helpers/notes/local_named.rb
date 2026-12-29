require_relative '../../texts/document'
require_relative '../../homes'
require_relative '../../local/resolver'
require_relative '../selection'

module Dude
  module Helpers
    module Notes
      def self.local_named(...) = LocalNamed.new(...)

      class LocalNamed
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
          missing = "no local at #{Homes.tilde(path)}"
          Document.new(path, missing, missing).run([])
        end
      end
    end
  end
end
