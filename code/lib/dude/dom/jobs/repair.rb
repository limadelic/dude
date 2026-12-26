require_relative '../../dudes/parentage'
require_relative '../../dudes/birth/transcript_file'
require_relative '../../job/reader'
require_relative 'move'
require_relative 'place'

module Dude
  module Dom
    module Jobs
      class Repair
        def initialize(dom, registry, label)
          @dom = dom
          @registry = registry
          @place = Place.new(label, registry.doms[dom]['path'])
        end

        def call
          jobs.each { |job| repair(job) }
        end

        private

        def jobs
          owner = @registry.parentage
          Job::Reader.new.call.select do |job|
            owner.dom(job[:name]) == @dom &&
              Dudes::Birth::TranscriptFile.new(job[:sessionId]).exist?
          end
        end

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
