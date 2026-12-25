require_relative '../job/reader'
require_relative 'live_session'
require_relative 'move'
require_relative 'place'

module Dude
  module Dom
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
        Job::Reader.new.call.select do |job|
          @registry.roster.dig(job[:name], 'dom') == @dom
        end
      end

      def repair(job)
        place = @place.of(job[:cwd])
        return Move.new(@dom, job[:name], place).call if place

        session = LiveSession.new(job[:sessionId])
        off = session.folders.any? { |folder| @place.of(folder) }
        session.move(job[:cwd]) if off
      end
    end
  end
end
