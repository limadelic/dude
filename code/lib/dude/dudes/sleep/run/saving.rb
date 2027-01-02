require_relative 'keep'

module Dude
  module Dudes
    module Sleep
      module Run
        module Saving
          private

          def save(row, job, path)
            @parked.save(
              @name, row['sessionId'], row['cwd'], flags(job),
              keep(path, job).merge('job' => row['id'])
            )
          end

          def keep(path, job)
            kept = path ? Keep.new(path).snapshot(job) : {}
            { 'color' => @parked.read.dig(@name, 'color') }.merge(kept).compact
          end

          def flags(job)
            respawn = job && job['respawnFlags']
            respawn && without_name(respawn)
          end

          def without_name(flags)
            at = flags.index { |word| name?(word) }
            return flags unless at

            size = flags[at] == '--name' ? 2 : 1
            flags.reject.with_index { |_, i| (at...at + size).cover?(i) }
          end

          def name?(word) = word == '--name' || word.start_with?('--name=')
        end
      end
    end
  end
end
