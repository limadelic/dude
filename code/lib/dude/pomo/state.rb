require_relative '../env'
require_relative '../files'

module Dude
  module Pomo
    class State
      def initialize(files: Files, env: Env)
        @files = files
        @env = env
      end

      def status_path
        @env.fetch('POMO_STATUS_FILE', '/tmp/pomo.status')
      end

      def lock_path
        name = File.basename(status_path, '.status')
        File.join(File.dirname(status_path), "#{name}.lock")
      end

      def active?
        @files.exist?(status_path)
      end

      def read
        return nil unless @files.exist?(status_path)

        label, end_time, round = @files.read(status_path).split('|')
        return nil if label == 'transitioning'

        [label, end_time.to_i, round ? round.to_i : 1]
      end

      def write(label, end_time, round)
        @files.write(status_path, "#{label}|#{end_time}|#{round}\n")
      end

      def lock(pid)
        @files.write(lock_path, "#{pid}\n")
      end

      def locked_pid
        return nil unless @files.exist?(lock_path)

        @files.read(lock_path).to_i
      end

      def clear
        [status_path, lock_path].each do |file|
          @files.delete(file) if @files.exist?(file)
        end
      end
    end
  end
end
