require_relative '../../claude/cli'
require_relative '../../claude/agents'

module Dude
  module Dudes
    module Birth
      class Jobs
        Cli = Claude::Cli
        Agents = Claude::Agents
        Failed = Claude::Failure::Failed
        Missing = Claude::Failure::Missing

        def initialize(name, agents = Agents.new, claude = Cli)
          @name = name
          @agents = agents
          @claude = claude
        end

        def note = @before = rows.map { |row| row['id'] }

        def drop
          fresh.each do |job|
            %w[stop rm].each { |verb| quietly(verb, job) }
          end
        end

        private

        def rows = @agents.rows('--all')

        def fresh
          return [] unless @before

          rows.select { |row| mine?(row) }.map { |row| row['id'] }
        rescue Missing
          []
        end

        def mine?(row) = row['name'] == @name && !@before.include?(row['id'])

        def quietly(*arguments)
          @claude.run(*arguments)
        rescue Failed, Missing
          nil
        end
      end
    end
  end
end
