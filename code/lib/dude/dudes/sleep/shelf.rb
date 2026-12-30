require_relative '../../claude/cli'
require_relative '../../claude/job/find'
require_relative '../../claude/job/state'
require_relative 'run/saving'
require_relative 'scratch'

module Dude
  module Dudes
    module Sleep
      class Shelf
        include Claude
        include Job
        include Failure
        include Run::Saving
        OPEN = %w[working blocked].freeze

        def initialize(name, session, parked)
          @name = name
          @session = session
          @parked = parked
        end

        def call
          path = Find.session(@session)
          shelve(path) if path
        rescue SystemCallError => e
          raise Failed, e.message
        end

        private

        def shelve(path)
          job = State.read(path)
          return if open_work?(job)

          id = File.basename(File.dirname(path))
          save(row(id, job), job, path) unless @parked.read.key?(@name)
          Scratch.new(id).shelve(File.dirname(path))
        end

        def row(id, job)
          {
            'id' => id, 'cwd' => job['cwd'],
            'sessionId' => job['resumeSessionId'] || job['sessionId']
          }
        end

        def open_work?(job)
          OPEN.include?(job['state']) || job['needs'] || job['inFlight']
        end
      end
    end
  end
end
