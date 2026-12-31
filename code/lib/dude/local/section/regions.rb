require 'yaml'
require_relative '../../files'
require_relative '../../terminal'

module Dude
  module Local
    module Section
      class Regions
        UNREADABLE = 'cannot read ~/.claude/.eli.yml'

        def initialize(path)
          @path = path
        end

        def list
          names = section.fetch('regions', nil)
          return [] if names.nil?
          return names.keys if names.is_a?(Hash)

          Terminal.abort UNREADABLE
        end

        private

        def section
          data = YAML.safe_load(Files.found(@path).to_s) || {}
          global = data.is_a?(Hash) ? data['global'] || {} : nil
          global.is_a?(Hash) ? global : Terminal.abort(UNREADABLE)
        rescue StandardError
          Terminal.abort UNREADABLE
        end
      end
    end
  end
end
