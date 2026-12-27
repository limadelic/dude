require_relative 'merge'
require_relative 'riley'
require_relative 'writer'

module Dude
  module Local
    module Recap
      class Compact
        def initialize(
          transcript, block, merge: Merge, writer: Writer, riley: Riley
        )
          @transcript = transcript
          @block = block
          @merge = merge
          @writer = writer
          @riley = riley
        end

        def call
          path = @block.path
          return unless path

          merge = @merge.new(@transcript)
          merge.locked(path) { record(merge) }
          summary(path)
        end

        private

        def record(merge)
          merge.mark if @writer.new(merge, @block).call
        end

        def summary(path)
          head = "The local at #{path} holds all state."
          riley = @riley.new(path).line
          return "#{head} Keep only this path." unless riley

          "#{head} Keep only the riley below and this path.\n#{riley}"
        end
      end
    end
  end
end
