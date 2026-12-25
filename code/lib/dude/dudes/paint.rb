require_relative '../job/reader'
require_relative '../job/state_file'

module Dude
  module Dudes
    class Paint
      COLOR = /\A(red|blue|green|yellow|purple|orange|pink|cyan|default)\z/

      def self.job_of(session_id)
        return unless session_id

        Dude::Job::Reader.new.call.find do |job|
          [job[:sessionId], job[:resumeSessionId]].include?(session_id)
        end
      end

      def initialize(session_id, color)
        @session_id = session_id
        @color = color
      end

      def call
        job = self.class.job_of(@session_id)
        return false unless job

        change(Dude::Job::StateFile.new("#{job[:dir]}/state.json"))
        true
      end

      private

      def change(file)
        return file.remove('color') if @color == 'default'

        file.merge('color' => @color)
      end
    end
  end
end
