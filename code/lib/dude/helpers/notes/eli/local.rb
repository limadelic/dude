require_relative '../../../local/block'
require_relative '../../../local/resolver'
require_relative '../../../local/session'
require_relative '../../../dudes/checks/eli_argv'
require_relative '../../../eli'
require_relative '../../../homes'

module Dude
  module Helpers
    module Notes
      module Eli
        class Local
          def initialize(registry)
            @registry = registry
          end

          def call
            session = Dude::Local::Session.current.name
            name = session || 'dude'
            path = Dude::Local::Resolver.path_of(name)
            abort missing(name, path, session) unless path && File.exist?(path)
            Dude::Eli.local(eli_argv(name, path))
          end

          private

          def missing(name, path, session)
            return "failed: no local at #{Dude::Homes.tilde(path)}" if path
            return "failed: #{Dude::Local::Block.missing(name)}" if session

            "failed: no dude named #{name}"
          end

          def eli_argv(name, path)
            Dude::Dudes::Checks::EliArgv.new(@registry.roster).call(name, path)
          end
        end
      end
    end
  end
end
