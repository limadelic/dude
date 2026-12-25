require 'json'
require_relative '../dudes/transcript_wait'
require_relative '../transcript/dude_registry'
require_relative 'label'
require_relative 'move'
require_relative 'place'

module Dude
  module Dom
    class Seat
      def initialize(name, job)
        @name = name
        @job = job
      end

      def call
        place = dom && place_of(state['cwd'])
        return unless place && Dudes::TranscriptWait.new(state['sessionId']).call

        Move.new(dom, @name, place).call
      end

      private

      def place_of(folder)
        return folder if Place.inside?(folder, label)

        Place.new(label, registry.doms[dom]['path']).of(folder)
      end

      def label = @label ||= Label.new(dom, registry).call

      def dom = registry.roster.dig(@name, 'dom')

      def registry
        @registry ||= Transcript::DudeRegistry.new.tap(&:load)
      end

      def state
        @state ||= JSON.load_file("#{Dir.home}/.claude/jobs/#{@job}/state.json")
      end
    end
  end
end
