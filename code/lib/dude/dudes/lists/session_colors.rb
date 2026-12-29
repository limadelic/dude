require_relative '../sleep/parked'
require_relative '../../dom/store'
require_relative '../../job/find'

module Dude
  def self.backgrounds = Dudes.backgrounds

  module Dudes
    def self.job_colors(...) = Lists.job_colors(...)
    def self.backgrounds = Lists.backgrounds

    module Lists
      def self.job_colors(...) = SessionColors.new(...)
      def self.backgrounds = SessionColors.backgrounds

      class SessionColors
        Find = Job::Find
        Parked = Sleep::Parked

        REMOVED = Dom::Store::REMOVED

        BACKGROUNDS = {
          'red' => '48;2;240;71;71', 'green' => '48;2;22;163;74',
          'yellow' => '48;2;202;138;4', 'blue' => '48;2;106;155;204',
          'purple' => '48;2;133;127;189', 'cyan' => '48;2;8;145;178',
          'orange' => '48;2;217;119;87', 'pink' => '48;5;205'
        }

        def self.backgrounds = BACKGROUNDS

        def initialize(jobs, parked = Parked.new)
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
          return paint(name, live['sessionId']) if live && !data['removed']
          return paint(name, data['id']) if off?(name, data)

          paint(name, data['id'], REMOVED)
        end

        def live(row)
          return paint(row['name'], row['sessionId']) unless pid?(row)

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

        def off?(name, data)
          !data['removed'] && @parked.read.key?(name)
        end

        def background(session_id)
          code = BACKGROUNDS[color(session_id)]
          "38;2;0;0;0;#{code}" if code
        end

        def color(session_id)
          return unless session_id

          name = Find.among(@jobs, session_id)&.dig(:color)
          name if BACKGROUNDS.key?(name)
        end
      end
    end
  end
end
