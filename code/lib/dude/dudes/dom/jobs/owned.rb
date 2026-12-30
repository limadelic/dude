require_relative '../../../claude/job/reader'
require_relative '../../../claude/transcript/record'

module Dude
  module Dudes
    module Dom
      module Jobs
        class Owned
          Record = Claude::Transcript::Record
          Reader = Claude::Job::Reader

          def initialize(dom, owner)
            @dom = dom
            @owner = owner
          end

          def call
            Reader.new.call.select do |job|
              @owner.dom(job[:name]) == @dom &&
                Record.new(job[:sessionId]).exist?
            end
          end
        end
      end
    end
  end
end
