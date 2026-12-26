module Dude
  module Pomo
    class State
      def status_path
        ENV.fetch('POMO_STATUS_FILE', '/tmp/pomo.status')
      end

      def lock_path
        name = File.basename(status_path, '.status')
        File.join(File.dirname(status_path), "#{name}.lock")
      end

      def active?
        File.exist?(status_path)
      end

      def read
        return nil unless File.exist?(status_path)

        label, end_time, round = File.read(status_path).split('|')
        return nil if label == 'transitioning'

        [label, end_time.to_i, round ? round.to_i : 1]
      end

      def write(label, end_time, round)
        File.write(status_path, "#{label}|#{end_time}|#{round}\n")
      end

      def lock(pid)
        File.write(lock_path, "#{pid}\n")
      end

      def locked_pid
        return nil unless File.exist?(lock_path)

        File.read(lock_path).to_i
      end

      def clear
        [status_path, lock_path].each do |file|
          File.delete(file) if File.exist?(file)
        end
      end
    end
  end
end
