require 'json'
require_relative '../status_file'

module Dude
  module StatusLine
    module Spend
      class DailyCheckpoint
        def initialize(path = nil)
          @path = path || StatusFile.path(StatusFile.home)
        end

        def read
          data = read_all
          fields(data)
        end

        def write(spent:, date:, month_spend_at_day_start: nil,
          days_left: nil)
          data = read_all
          update_data(
            data, spent, date, month_spend_at_day_start, days_left
          )
          write_file(data)
        end

        private

        def read_all
          return {} unless File.exist?(@path)

          JSON.parse(File.read(@path))
        rescue JSON::ParserError
          {}
        end

        def update_data(data, spent, date, month_spend_at_day_start,
          days_left)
          data['spent'] = spent
          data['date'] = date
          data['month_spend_at_day_start'] = month_spend_at_day_start if
            month_spend_at_day_start
          data['days_left'] = days_left if days_left
        end

        def write_file(data)
          tmp = "#{@path}.tmp.#{$$}"
          File.write(tmp, JSON.generate(data))
          File.rename(tmp, @path)
        end

        def field(data, key, data_key)
          data.key?(data_key) ? { key => data[data_key] } : {}
        end

        def fields(data)
          field(data, :spent, 'spent')
            .merge(field(data, :date, 'date'))
            .merge(
              field(
                data, :month_spend_at_day_start,
                'month_spend_at_day_start'
              )
            )
            .merge(field(data, :days_left, 'days_left'))
        end
      end
    end
  end
end
