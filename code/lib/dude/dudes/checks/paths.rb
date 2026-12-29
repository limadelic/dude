require_relative '../../loops/agents'
require_relative '../../local/resolver'
require_relative '../../files'

module Dude
  module Dudes
    module Checks
      class Paths
        Resolver = Local::Resolver

        def initialize(
          agents: Loops.agents, resolver: Resolver
        )
          @cwds = agents.rows('--all').to_h { |row| [row['name'], row['cwd']] }
          @resolver = resolver
        end

        def of(name)
          input = { 'name' => name, 'cwd' => @cwds[name] }
          path = @resolver.new(input, nil).path
          path if path && Files.exist?(path)
        end
      end
    end
  end
end
