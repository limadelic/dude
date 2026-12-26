require_relative 'claude'
require_relative 'fork_local'
require_relative 'fork_row'
require_relative 'fork_session'
require_relative 'hush'
require_relative 'paint'
require_relative '../dom/sort'

module Dude
  module Dudes
    class ForkCreation
      def initialize(dude, suffix, registry)
        @dude = dude
        @name = "#{dude.name} ⑂ #{suffix}"
        @row = ForkRow.new(@name, dude, suffix)
        @local = ForkLocal.new(@name)
        @session = ForkSession.new(@name, dude, registry)
      end

      def call
        Hush.run { attempt { make } }
      end

      private

      def attempt
        yield
        true
      rescue StandardError, SignalException => e
        quit(e)
      end

      def make
        @row.add
        @local.make
        id = @session.start
        @row.add(id)
        finish(id)
      end

      def finish(id)
        @session.wait(id)
        beside(id)
        puts "made: #{@name}"
      end

      def beside(id)
        color = Paint.job_of(@dude.id)&.dig(:color)
        Paint.new(id, color).call if color
        Dom::Sort.new(@dude.dom).call if @dude.dom
      end

      def quit(error)
        undo
        raise error if error.is_a?(Claude::Missing)
        return interrupt if error.is_a?(SignalException)

        warn "failed: #{@name}: #{error.message}"
        false
      end

      def interrupt
        warn 'failed: interrupted'
        exit 1
      end

      def undo
        Hush.quiet
        Hush.each([@row, @local, @session], &:drop)
      end
    end
  end
end
