require_relative '../../claude/cli'
require_relative 'revive'
require_relative 'wake'
require_relative 'arrive'
require_relative 'run/resume_flags'
require_relative '../parentage'
require_relative '../birth/hush'
require_relative '../dom/jobs/sort'

module Dude
  module Dudes
    module Sleep
      class Relaunch
        include Dudes::Sleep
        Failed = Claude::Failure::Failed
        NoState = Claude::Failure::NoState
        Named = Claude::Failure::Named
        LIMIT = Revive::LIMIT
        ResumeFlags = Run::ResumeFlags
        Parentage = Dudes::Parentage
        Sort = Dom::Jobs::Sort
        Hush = Dudes::Birth::Hush

        def initialize(targets)
          @targets = targets
        end

        def call
          starts = @targets.map { |name, id, folder| start(name, id, folder) }
          settled = land(starts)
          sort(settled)
          settled
        end

        private

        def land(starts)
          revive = Revive.new(launches(starts))
          waits = revive.call
          seat(starts.map { |start| settle(start, waits, revive.failed) })
        end

        def sort(settled)
          doms = settled.select { |_, status, _| status == :launched }
            .map { |name, _, _| dom_of(name) }.compact.uniq
          doms.each { |dom| Hush.attempt { Sort.new(dom).call } }
        end

        def dom_of(name) = Parentage.new(registry.known_rows).dom(name)

        def registry = @registry ||= ResumeFlags.loaded

        def seat(settled)
          settled.map { |name, status, job| seat_one(name, status, job) }
        end

        def seat_one(name, status, job)
          return [name, status, job] unless status == :launched

          Arrive.new(name, job).call
          [name, status, job]
        rescue Failed => e
          [name, :failed, failure(name, e)]
        end

        def start(name, id, folder)
          return [name, :failed, "#{name} has no session"] unless id

          job = Wake.new(name, id, folder).call
          [name, job ? :launched : :on, job]
        rescue Failed => e
          [name, :failed, failure(name, e)]
        end

        def failure(name, error)
          return error.message if error.is_a?(NoState)
          return error.message if error.is_a?(Named)

          "#{name}: #{error.message}"
        end

        def launches(starts)
          found = starts.select { |_name, status, _job| status == :launched }
          found.to_h { |name, _status, job| [name, job] }
        end

        def settle((name, status, value), waits, failed)
          return [name, :failed, failed[name]] if failed.key?(name)
          return [name, status, value] unless waits.key?(name)

          limit = LIMIT
          text = "#{name}: not live after #{limit} s, state #{waits[name]}"
          [name, :failed, text]
        end
      end
    end
  end
end
