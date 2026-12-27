require 'json'
require 'time'

module Dude
  module Local
    module Recap
      class Marker
        KEY = 'merged'

        def initialize(cache)
          @cache = cache
        end

        def time
          Time.parse(data.fetch(KEY))
        rescue KeyError, ArgumentError, TypeError
          nil
        end

        def write(time)
          temp = "#{@cache}.#{Process.pid}.tmp"
          File.write(temp, JSON.generate(data.merge(KEY => stamp(time))))
          File.rename(temp, @cache)
        rescue SystemCallError
          nil
        end

        private

        def stamp(time)
          time.getutc.iso8601(3)
        end

        def data
          value = JSON.parse(File.read(@cache))
          value.is_a?(Hash) ? value : {}
        rescue JSON::ParserError, SystemCallError
          {}
        end
      end
    end
  end
end
