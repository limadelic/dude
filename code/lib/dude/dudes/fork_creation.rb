require_relative 'claude'
require_relative 'fork_local'
require_relative 'fork_row'
require_relative 'fork_session'
require_relative 'fork_steps'
require_relative 'fork_words'
require_relative 'hush'
require_relative 'undo'

module Dude
  module Dudes
    class ForkCreation
      def self.of(dude, suffix, registry)
        name = "#{dude.name} ⑂ #{suffix}"
        parts = [
          ForkRow.new(name, dude, suffix),
          ForkLocal.new(name),
          ForkSession.new(name, dude, registry)
        ]
        new(ForkSteps.new(dude, *parts), Undo.new(*parts), ForkWords.new(name))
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
