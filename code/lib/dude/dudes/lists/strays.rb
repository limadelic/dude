require_relative '../../job/find'
require_relative '../../uninstall/real_path'

module Dude
  module Dudes
    module Lists
      class Strays
        def initialize(rows, jobs, doms)
          @rows = rows
          @jobs = jobs
          @doms = doms
        end

        def call
          @rows.filter_map do |row|
            cwd = job(row)&.dig(:cwd) || row['cwd']
            next if cwd && @doms.include?(Uninstall::RealPath.folder(cwd))

            row.slice('name', 'sessionId', 'state').merge('cwd' => cwd)
          end
        end

        private

        def job(row)
          Dude::Job::Find.among(@jobs, row['sessionId'])
        end
      end
    end
  end
end
