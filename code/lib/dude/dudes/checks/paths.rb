require_relative '../../loops/agents'
require_relative '../../local/resolver'
require_relative '../../files'

module Dude
  module Dudes
    module Checks
      class Paths
        def initialize(
          agents: Loops::Agents.new, resolver: Local::Resolver, files: Files
        )
          @cwds = agents.rows('--all').to_h { |row| [row['name'], row['cwd']] }
          @resolver = resolver
          @files = files
        end

        def of(name)
          input = { 'name' => name, 'cwd' => @cwds[name] }
          path = @resolver.new(input, nil).path
          path if path && @files.exist?(path)
        end
      end
    end
  end
end
