require 'json'
require_relative '../files'
require_relative 'git_check'
require_relative 'mover'

module Dude
  class Uninstall
    class JobOrders
      def initialize(home, folder, ids)
        @home = home
        @folder = folder
        @ids = ids
        @git = GitCheck.new
      end

      def run
        states.filter_map do |state|
          move(File.dirname(state)) if @ids.include?(session(state))
        end
      end

      private

      def states = Files.glob(File.join(@home, 'jobs', '*', 'state.json'))

      def session(state)
        JSON.parse(Files.read(state))['sessionId']
      rescue JSON::ParserError, TypeError, SystemCallError
        nil
      end

      def move(job)
        order = File.join(job, 'order')
        return unless Files.file?(order)

        rel = "jobs/#{File.basename(job)}/order"
        return "#{rel} (#{GitCheck::REASON})" if @git.tracked?(order)

        "#{rel} (cannot move)" unless Mover.move(order, File.join(@folder, rel))
      end
    end
  end
end
