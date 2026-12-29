require 'json'
require 'time'
require_relative '../../files'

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
          Files.replace(@cache, JSON.generate(data.merge(KEY => stamp(time))))
        rescue SystemCallError
          nil
        end

        private

        def stamp(time)
          time.getutc.iso8601(3)
        end

        def data
          value = Files.data(Files.text(@cache))
          value.is_a?(Hash) ? value : {}
        end
      end
    end
  end
end
