require_relative '../parentage'
require_relative '../birth/start_folder'
require_relative '../../dom/jobs/move'
require_relative '../resume_flags'

module Dude
  module Dudes
    module Sleep
      class Arrive
        Parentage = Dudes::Parentage
        StartFolder = Birth::StartFolder
        Move = Dom::Jobs::Move

        def initialize(name, job, registry = nil)
          @name = name
          @job = job
          @registry = registry
        end

        def call
          return unless dom

          Move.new(dom, @name, place: folder, job: @job).call
        end

        private

        def folder = StartFolder.of(@name, dom, registry)

        def dom = Parentage.new(registry.known_rows).dom(@name)

        def registry = @registry ||= ResumeFlags.loaded
      end
    end
  end
end
