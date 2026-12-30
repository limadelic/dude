require_relative '../../env'
require_relative '../../files'
require_relative '../../claude/cli'
require_relative '../../claude/no_state'
require_relative 'run/keep'
require_relative 'scratch'

module Dude
  module Dudes
    module Sleep
      class Restore
        Keep = Run::Keep
        NoState = Claude::NoState

        def initialize(name, job, parked)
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
          unless Files.exist?(state_path)
            raise NoState, 'the session did not start'
          end

          Keep.new(state_path).restore(row)
        end

        def state_path
          File.join(Env.claude, 'jobs', @job, 'state.json')
        end
      end
    end
  end
end
