require_relative '../../files'

module Dude
  module Dudes
    module Talk
      class Field
        def initialize(path, key)
          @path = path
          @key = key
        end

        def text
          return unless @path

          clean[/^- #{@key}: (.+)$/, 1]
        end

        private

        def clean = Files.text(@path).to_s.dup.force_encoding('UTF-8').scrub
      end
    end
  end
end
