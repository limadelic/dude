module Dude
  module Silo
    class SessionColors
      BACKGROUNDS = {
        'red' => '41', 'green' => '42', 'yellow' => '43', 'blue' => '44',
        'purple' => '45', 'cyan' => '46', 'orange' => '48;5;208',
        'pink' => '48;5;205'
      }

      def initialize(jobs)
        @jobs = jobs
      end

      def paint(name, session_id, *styles)
        codes = [background(session_id), *styles].compact
        return "  #{name}" if codes.empty?

        "  #{codes.map { |code| "\e[#{code}m" }.join}#{name}\e[0m"
      end

      private

      def background(session_id)
        return unless session_id

        job = @jobs.find { |item| matches?(item, session_id) }
        code = BACKGROUNDS[job&.dig(:color)]
        "30;#{code}" if code
      end

      def matches?(job, session_id)
        [job[:sessionId], job[:resumeSessionId]].include?(session_id)
      end
    end
  end
end
