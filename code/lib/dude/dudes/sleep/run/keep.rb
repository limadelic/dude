require_relative '../../../claude/job/state_file'
require_relative '../../../files'

module Dude
  module Dudes
    module Sleep
      module Run
        class Keep
          StateFile = Claude::Job::StateFile

          def initialize(path, state = StateFile.new(path))
            @dir = File.dirname(path)
            @state = state
          end

          def snapshot(job)
            {
              'color' => job['color'],
              'label' => job['cwd'],
              'originCwd' => job['originCwd'],
              'order' => order
            }.compact
          end

          def restore(row)
            @state.merge(changes(row))
            Files.write(order_path, row['order']) if row['order']
          end

          private

          def changes(row)
            {
              'color' => row['color'],
              'cwd' => row['label'],
              'originCwd' => row['originCwd']
            }.compact
          end

          def order
            Files.read(order_path) if Files.exist?(order_path)
          end

          def order_path
            File.join(@dir, 'order')
          end
        end
      end
    end
  end
end
