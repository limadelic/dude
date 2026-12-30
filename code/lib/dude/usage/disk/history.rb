require_relative 'alerts'

module Dude
  module Usage
    module Disk
      class History
        HOUR = 60 * 60
        DAY = 24 * HOUR
        FULL = 20 * HOUR
        KEPT = 25 * HOUR
        STEP = 0.5

        def initialize(old, snap, folders)
          @old = old
          @snap = snap
          @folders = folders
        end

        def state
          {
            'last' => @snap, 'day' => day,
            'warned' => warned, 'hours' => hours
          }
        end

        def lines(owners)
          time = Time.at(@snap['at'])
          fresh.map { |alert| alert.line(time, owners.of(alert.path)) }
        end

        private

        def day
          old = @old['day']
          old && age(old) < DAY ? old : @old['last']
        end

        def base = (day if day && age(day) >= FULL)

        def hours
          old = @old.fetch('hours', []).select { |entry| age(entry) <= KEPT }
          [*old, @snap.slice('at', 'totals')]
        end

        def warned
          seen.merge(fresh.to_h { |alert| [alert.key, mark(alert)] })
        end

        def mark(alert) = { 'at' => @snap['at'], 'gb' => alert.size }

        def fresh
          alerts = Alerts.new(@folders, @snap, @old['last'], base).list
          alerts.reject { |alert| told?(alert) }
        end

        def told?(alert)
          old = seen[alert.key]
          old && (alert.size - old['gb']).abs < STEP
        end

        def seen
          @old.fetch('warned', {}).select { |_, entry| age(entry) < DAY }
        end

        def age(entry) = @snap['at'] - entry['at']
      end
    end
  end
end
