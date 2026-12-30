require_relative '../../files'
require_relative 'git_check'
require_relative 'mover'

module Dude
  module Start
    class Uninstall
      class JobOrders
        REASON = GitCheck::REASON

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
          data = Files.data(Files.text(state))
          data['sessionId'] if data.is_a?(Hash)
        end

        def target(rel) = File.join(@folder, rel)

        def move(job)
          order = File.join(job, 'order')
          return unless Files.file?(order)

          rel = "jobs/#{File.basename(job)}/order"
          return "#{rel} (#{REASON})" if @git.tracked?(order)

          "#{rel} (cannot move)" unless Mover.move(order, target(rel))
        end
      end
    end
  end
end
