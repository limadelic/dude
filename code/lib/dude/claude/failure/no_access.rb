require 'shellwords'
require_relative '../../env'
require_relative '../../files'

module Dude
  module Claude
    module Failure
      class NoAccess < StandardError
        include Errno

        DENIED = [EACCES, EPERM, EROFS].freeze

        def self.denied?(error) = DENIED.any? { error.is_a?(_1) }

        def initialize(error) = super(closed(error) || error.message)

        private

        def sentence(path)
          "no access to #{Env.tilde(path)}, " \
            "type: chmod u+rwX #{Shellwords.escape(path)}"
        end

        def closed(error)
          place = paths(error).flat_map { [_1, File.dirname(_1)] }
            .map { nearest(_1) }.find { shut?(_1) }
          sentence(place) if place
        end

        def paths(error)
          pair = error.message[/ - \((.+)\)\z/m, 1]
          return pair.split(', ') if pair

          [error.message[/ - (.+)\z/m, 1] || Env.claude]
        end

        def nearest(path)
          Files.exist?(path) ? path : nearest(File.dirname(path))
        end

        def shut?(path)
          !Files.readable?(path) || !Files.writable?(path) ||
            (Files.directory?(path) && !Files.executable?(path))
        end
      end
    end
  end
end
