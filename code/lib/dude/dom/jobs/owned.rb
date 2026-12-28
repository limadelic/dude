require_relative '../../job/reader'
require_relative '../../dudes/birth/transcript_file'

module Dude
  module Dom
    module Jobs
      class Owned
        def initialize(dom, owner)
          @dom = dom
          @owner = owner
        end

        def call
          Job.reader.call.select do |job|
            @owner.dom(job[:name]) == @dom &&
              Dudes.log_file(job[:sessionId]).exist?
          end
        end
      end
    end
  end
end
