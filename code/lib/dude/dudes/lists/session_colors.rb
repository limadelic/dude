require_relative '../sleep/parked'
require_relative '../../dom/store'

module Dude
  module Dudes
    module Lists
      class SessionColors
        BACKGROUNDS = {
          'red' => '48;2;255;110;110', 'green' => '42',
          'yellow' => '48;2;255;215;0', 'blue' => '48;2;95;175;255',
          'purple' => '45', 'cyan' => '46', 'orange' => '48;5;208',
          'pink' => '48;5;205'
        }

        def initialize(jobs, parked = Sleep::Parked.new)
          @jobs = jobs
          @parked = parked
        end

        def paint(name, session_id, *styles)
          "  #{tint(name, session_id, *styles)}"
        end

        def tint(name, session_id, *styles)
          codes = [background(session_id), *styles].compact
          return name if codes.empty?

          "#{codes.map { |code| "\e[#{code}m" }.join}#{name}\e[0m"
        end

        def roster_line(name, data, live)
          return paint(name, pid_id(live)) if live && !data['removed']
          return paint(name, data['id']) if off?(name, data)

          paint(name, data['id'], Dom::Store::REMOVED)
        end

        def live(row)
          return paint(row['name'], nil) unless pid?(row)

          paint(row['name'], row['sessionId'], '1')
        end

        def row_colored?(data, live)
          colored?(live ? live['sessionId'] : data['id'])
        end

        def colored?(session_id)
          !color(session_id).nil?
        end

        private

        def pid?(live) = live['pid']

        def pid_id(live)
          pid?(live) ? live['sessionId'] : nil
        end

        def off?(name, data)
          !data['removed'] && @parked.read.key?(name)
        end

        def background(session_id)
          code = BACKGROUNDS[color(session_id)]
          "30;#{code}" if code
        end

        def color(session_id)
          return unless session_id

          name = @jobs.find { |item| matches?(item, session_id) }&.dig(:color)
          name if BACKGROUNDS.key?(name)
        end

        def matches?(job, session_id)
          [job[:sessionId], job[:resumeSessionId]].include?(session_id)
        end
      end
    end
  end
end
