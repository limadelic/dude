require 'json'
require_relative 'git_check'
require_relative 'mover'

module Dude
  class Uninstall
    class Parked
      def initialize(home, folder, names)
        @dude = File.join(home, 'dude')
        @folder = folder
        @names = names
        @git = GitCheck.new
      end

      def run
        return [] unless gone?

        notes = jobs.flat_map { move_job(_1) }
        notes.empty? ? index : notes
      end

      private

      def gone?
        data = read
        data.is_a?(Hash) && !data.empty? &&
          data.keys.all? { @names.include?(_1) } && !@git.tracked?(off_json)
      end

      def read
        JSON.load_file(off_json)
      rescue JSON::ParserError, SystemCallError
        nil
      end

      def jobs = read.values.filter_map { _1['job'] if _1.is_a?(Hash) }.uniq

      def off_json = File.join(@dude, 'off.json')

      def index
        return ['dude/off.json (cannot move)'] unless off_moved?

        remove(File.join(@dude, 'off'))
        []
      end

      def off_moved? = Mover.move(off_json, File.join(@folder, 'dude/off.json'))

      def move_job(job)
        dir = File.join(@dude, 'off', job)
        return [] unless File.directory?(dir) && !File.symlink?(dir)

        names = Dir.children(dir).select { File.file?(File.join(dir, _1)) }
        names.filter_map { move_file(job, _1) }.tap { remove(dir) }
      end

      def move_file(job, name)
        path = File.join(@dude, 'off', job, name)
        rel = "dude/off/#{job}/#{name}"
        return "#{rel} (#{GitCheck::REASON})" if @git.tracked?(path)

        "#{rel} (cannot move)" unless Mover.move(path, File.join(@folder, rel))
      end

      def remove(dir)
        return if File.symlink?(dir) || !Dir.exist?(dir)

        Dir.rmdir(dir) if Dir.empty?(dir)
      end
    end
  end
end
