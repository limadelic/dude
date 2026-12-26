require_relative '../claude'
require_relative '../claude/no_state'
require_relative 'run/keep'
require_relative 'parked'
require_relative 'scratch'

module Dude
  module Dudes
    module Sleep
      class Restore
        def initialize(name, job, parked = Parked.new)
          @name = name
          @job = job
          @parked = parked
        end

        def call
          row = @parked.read[@name]
          keep(row) if row
          @parked.forget(@name)
        end

        private

        def keep(row)
          restore_keys(row)
          Scratch.new(row['job']).restore(@job) if row['job']
        end

        def restore_keys(row)
          Run::Keep.new(state_path).restore(row)
        rescue Errno::ENOENT
          raise Claude::NoState, Claude.no_state(@job)
        end

        def state_path
          File.join(Dir.home, '.claude', 'jobs', @job, 'state.json')
        end
      end
    end
  end
end
