require_relative '../../../claude/cli'
require_relative '../../../claude/agents'

module Dude
  module Dudes
    module Birth
      module Forks
        class FreshJobs
          Cli = Claude::Cli
          Agents = Claude::Agents
          Failed = Claude::Failure::Failed
          Missing = Claude::Failure::Missing

          def self.live = Agents.new.rows('--all')

          def self.ids = live.map { |row| row['id'] }

          def initialize(name, before)
            @name = name
            @before = before
          end

          def drop
            fresh.each { |job| %w[stop rm].each { |verb| quietly(verb, job) } }
          end

          private

          def fresh
            self.class.live.select { |row| mine?(row) }.map { |row| row['id'] }
          rescue Missing
            []
          end

          def mine?(row) = row['name'] == @name && !@before.include?(row['id'])

          def quietly(*arguments)
            Cli.run(*arguments)
          rescue Failed, Missing
            nil
          end
        end
      end
    end
  end
end
