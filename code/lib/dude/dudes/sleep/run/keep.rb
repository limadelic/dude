require_relative '../../../job/state_file'
require_relative '../../../files'

module Dude
  module Dudes
    module Sleep
      module Run
        class Keep
          def initialize(path, state = Job::StateFile.new(path), files = Files)
            @dir = File.dirname(path)
            @state = state
            @files = files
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
            @files.write(order_path, row['order']) if row['order']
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
            @files.read(order_path) if @files.exist?(order_path)
          end

          def order_path
            File.join(@dir, 'order')
          end
        end
      end
    end
  end
end
