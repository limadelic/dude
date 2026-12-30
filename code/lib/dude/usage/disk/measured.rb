require 'json'
require_relative '../../clock'
require_relative '../../env'
require_relative '../../files'

module Dude
  module Usage
    module Disk
      class Measured
        OLD = 2 * 60 * 60
        DAY = 20 * 60 * 60
        FOLDERS = { 'dude' => 'claude', 'tmp' => 'tmp' }.freeze

        def self.path = File.join(Env.claude, 'dude', 'disk.json')

        def self.load
          text = Files.found(path)
          new(text) if text
        end

        def initialize(text)
          @last, @hours = JSON.parse(text).values_at('last', 'hours')
        end

        def sizes = FOLDERS.transform_values { |key| total(@last, key).round }

        def changes
          return {} unless base

          FOLDERS.transform_values do |key|
            (total(@last, key) - total(base, key)).round
          end
        end

        def note
          time = Time.at(@last['at'])
          time.strftime('measured %b %-d %H:%M') if Clock.now - time > OLD
        end

        private

        def total(entry, key) = entry['totals'][key]

        def base
          @hours&.find { |entry| @last['at'] - entry['at'] >= DAY }
        end
      end
    end
  end
end
