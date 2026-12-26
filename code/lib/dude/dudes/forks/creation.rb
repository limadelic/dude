require_relative '../claude'
require_relative 'local'
require_relative 'look'
require_relative 'row'
require_relative 'session'
require_relative 'steps'
require_relative 'words'
require_relative '../hush'
require_relative 'undo'

module Dude
  module Dudes
    module Forks
      class Creation
        def self.of(dude, suffix, registry)
          name = "#{dude.name} ⑂ #{suffix}"
          parts = [
            Row.new(name, dude, suffix),
            Local.new(name),
            Session.new(name, dude, registry)
          ]
          look = Look.new(dude)
          new(Steps.new(look, *parts), Undo.new(*parts), Words.new(name))
        end

        def initialize(steps, undo, words)
          @steps = steps
          @undo = undo
          @words = words
        end

        def call
          Hush.run { finish(@undo.call { make }) }
        end

        private

        def make
          @steps.call
          puts @words.made
        end

        def finish(error)
          return true unless error
          raise error if error.is_a?(Claude::Missing)

          warn @words.failed(error)
          error.is_a?(SignalException) ? exit(1) : false
        end
      end
    end
  end
end
