require 'json'
require_relative 'git_check'
require_relative 'mover'

module Dude
  class Uninstall
    class JobOrders
      def initialize(home, folder, ids,
        files: File, dirs: Dir, git: GitCheck.new)
        @home = home
        @folder = folder
        @ids = ids
        @files, @dirs, @git = files, dirs, git
      end

      def run
        states.filter_map do |state|
          move(File.dirname(state)) if @ids.include?(session(state))
        end
      end

      private

      def states = @dirs.glob(File.join(@home, 'jobs', '*', 'state.json'))

      def session(state)
        JSON.parse(@files.read(state))['sessionId']
      rescue JSON::ParserError, TypeError, SystemCallError
        nil
      end

      def move(job)
        order = File.join(job, 'order')
        return unless @files.exist?(order)

        rel = "jobs/#{File.basename(job)}/order"
        return "#{rel} (#{GitCheck::REASON})" if @git.tracked?(order)

        "#{rel} (cannot move)" unless Mover.move(order, File.join(@folder, rel))
      end
    end
  end
end
