require_relative '../../../../terminal'
require_relative '../../../../local/block'
require_relative '../../../../local/resolver'
require_relative '../../../../claude/session'
require_relative '../../../../local/checks/eli_argv'
require_relative '../../../../dudes/no_dude'
require_relative '../../../../eli'
require_relative '../../../../env'
require_relative '../../../../files'

module Dude
  module Interface
    module Commands
      module Notes
        module Eli
          class Local
            Session = Claude::Session
            include Dude::Local
            EliArgv = Local::Checks::EliArgv
            DudeEli = Dude::Eli
            NoDude = Dudes::NoDude

            def initialize(registry)
              @registry = registry
            end

            def call
              session = Session.current.name
              name = session || 'dude'
              path = Resolver.path_of(name)
              Terminal.abort missing(name, path, session) unless found?(path)
              DudeEli.local(eli_argv(name, path))
            end

            private

            def found?(path) = path && Files.exist?(path)

            def missing(name, path, session)
              return "no local at #{Env.tilde(path)}" if path
              return Block.missing(name) if session

              raise NoDude, "no dude named #{name}"
            end

            def eli_argv(name, path)
              EliArgv.new(@registry.roster).call(name, path)
            end
          end
        end
      end
    end
  end
end
