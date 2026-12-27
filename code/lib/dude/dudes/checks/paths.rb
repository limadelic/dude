require_relative '../../loops/agents'
require_relative '../../local/resolver'

module Dude
  module Dudes
    module Checks
      class Paths
        def initialize(
          agents: Loops::Agents.new, resolver: Local::Resolver,
          files: File, claude: "#{Dir.home}/.claude"
        )
          @cwds = agents.rows('--all').to_h { |row| [row['name'], row['cwd']] }
          @resolver = resolver
          @files = files
          @claude = claude
        end

        def of(name)
          input = { 'name' => name, 'cwd' => @cwds[name] }
          path = @resolver.new(input, @claude).path
          path if path && @files.exist?(path)
        end
      end
    end
  end
end
