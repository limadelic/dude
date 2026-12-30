require_relative '../../env'
require_relative '../../files'

module Dude
  module Interface
    module Pomo
      class State
        def status_path
          Env.fetch('POMO_STATUS_FILE', '/tmp/pomo.status')
        end

        def lock_path
          name = File.basename(status_path, '.status')
          File.join(File.dirname(status_path), "#{name}.lock")
        end

        def active?
          Files.exist?(status_path)
        end

        def read
          return nil unless Files.exist?(status_path)

          label, end_time, round = Files.read(status_path).split('|')
          return nil if label == 'transitioning'

          [label, end_time.to_i, round ? round.to_i : 1]
        end

        def write(label, end_time, round)
          Files.write(status_path, "#{label}|#{end_time}|#{round}\n")
        end

        def lock(pid)
          Files.write(lock_path, "#{pid}\n")
        end

        def locked_pid
          return nil unless Files.exist?(lock_path)

          Files.read(lock_path).to_i
        end

        def clear
          [status_path, lock_path].each do |file|
            Files.delete(file) if Files.exist?(file)
          end
        end
      end
    end
  end
end
