require_relative 'document'
require_relative '../../../local/path'
require_relative '../../../env'
require_relative '../../../local/resolver'
require_relative '../../target/selection'

module Dude
  module Interface
    module Commands
      module Notes
        class LocalNamed
          Selection = Interface::Target::Selection
          include Notes
          Resolver = Local::Resolver
          Path = Local::Path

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
            Document.new(Path.new(path), missing, missing).run([])
          end
        end
      end
    end
  end
end
