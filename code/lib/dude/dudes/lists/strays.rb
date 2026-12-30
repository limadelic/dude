require_relative '../../claude/job/find'
require_relative '../../files'

module Dude
  module Dudes
    module Lists
      class Strays
        Find = Claude::Job::Find

        def initialize(rows, jobs, doms)
          @rows = rows
          @jobs = jobs
          @doms = doms
        end

        def call
          @rows.filter_map do |row|
            cwd = job(row)&.dig(:cwd) || row['cwd']
            next if cwd && @doms.include?(Files.real(cwd) || cwd)

            row.slice('name', 'sessionId', 'state').merge('cwd' => cwd)
          end
        end

        private

        def job(row)
          Find.among(@jobs, row['sessionId'])
        end
      end
    end
  end
end
