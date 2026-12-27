require_relative '../../job/reader'
require_relative '../../dudes/birth/transcript_file'

module Dude
  module Dom
    module Jobs
      class Owned
        def initialize(
          dom,
          owner,
          reader = Job::Reader.new,
          transcripts = Dudes::Birth::TranscriptFile
        )
          @dom = dom
          @owner = owner
          @reader = reader
          @transcripts = transcripts
        end

        def call
          @reader.call.select do |job|
            @owner.dom(job[:name]) == @dom &&
              @transcripts.new(job[:sessionId]).exist?
          end
        end
      end
    end
  end
end
