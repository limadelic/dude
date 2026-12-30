require_relative '../../claude/job/find'

module Dude
  module Dudes
    module Lists
      class TwinGroups
        Find = Claude::Job::Find

        KEYS = %w[name sessionId pid state status cwd startedAt]

        def initialize(rows, jobs)
          @rows = rows
          @jobs = jobs
        end

        def call
          groups = @rows.group_by { |row| row['name'].to_s.strip }
          groups.select { |_, group| sessions(group).size > 1 }
            .map { |name, group| { name:, sessions: group.map { twin(_1) } } }
        end

        private

        def sessions(group) = group.map { |row| row['sessionId'] }.uniq

        def twin(row)
          row.slice(*KEYS).merge('color' => job(row)&.dig(:color))
        end

        def job(row)
          Find.among(@jobs, row['sessionId'])
        end
      end
    end
  end
end
