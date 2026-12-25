require 'fileutils'

module Dude
  module Dudes
    class Scratch
      def initialize(job, home: Dir.home)
        @job = job
        @home = home
      end

      def park
        return unless File.directory?(tmp) && !Dir.empty?(tmp)

        FileUtils.mkdir_p(File.dirname(parked))
        File.rename(tmp, parked)
      end

      def restore(job)
        return unless File.directory?(parked)

        target = File.join(@home, '.claude', 'jobs', job, 'tmp')
        return File.rename(parked, target) unless File.directory?(target)

        merge(target)
        Dir.rmdir(parked) if Dir.empty?(parked)
      end

      private

      def merge(target)
        Dir.children(parked).each do |name|
          next if File.exist?(File.join(target, name))

          File.rename(File.join(parked, name), File.join(target, name))
        end
      end

      def tmp
        File.join(@home, '.claude', 'jobs', @job, 'tmp')
      end

      def parked
        File.join(@home, '.claude', 'dude', 'off', @job)
      end
    end
  end
end
