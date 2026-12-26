require_relative '../../../job/state_file'

module Dude
  module Dudes
    module Sleep
      module Run
        class Keep
          def initialize(path)
            @path = path
            @dir = File.dirname(path)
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
            Job::StateFile.new(@path).merge(state_changes(row))
            File.write(order_path, row['order']) if row['order']
          end

          private

          def state_changes(row)
            {
              'color' => row['color'],
              'cwd' => row['label'],
              'originCwd' => row['originCwd']
            }.compact
          end

          def order
            File.read(order_path) if File.exist?(order_path)
          end

          def order_path
            File.join(@dir, 'order')
          end
        end
      end
    end
  end
end
