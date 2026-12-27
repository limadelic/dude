require_relative '../../dudes/parentage'
require_relative '../../dudes/birth/transcript_file'
require_relative '../../job/reader'
require_relative 'move'
require_relative 'owned'
require_relative 'place'

module Dude
  module Dom
    module Jobs
      class Repair
        def initialize(
          dom, registry, label, jobs: Owned.new(dom, registry.parentage)
        )
          @dom = dom
          @jobs = jobs
          @place = Place.new(label, registry.doms[dom]['path'])
        end

        def call
          @jobs.call.each { |job| repair(job) }
        end

        private

        def repair(job)
          place = @place.of(job[:cwd])
          return unless place

          id = File.basename(job[:dir])
          Move.new(@dom, job[:name], place: place, job: id).call
        end
      end
    end
  end
end
