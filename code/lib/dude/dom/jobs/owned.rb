require_relative '../../claude/job/reader'
require_relative '../../dudes/birth/transcript_file'

module Dude
  module Dom
    module Jobs
      class Owned
        TranscriptFile = Dudes::Birth::TranscriptFile
        Reader = Claude::Job::Reader

        def initialize(dom, owner)
          @dom = dom
          @owner = owner
        end

        def call
          Reader.new.call.select do |job|
            @owner.dom(job[:name]) == @dom &&
              TranscriptFile.new(job[:sessionId]).exist?
          end
        end
      end
    end
  end
end
