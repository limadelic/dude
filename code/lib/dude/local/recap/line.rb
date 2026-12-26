require_relative '../block'
require_relative 'merge'
require_relative 'riley'
require_relative 'writer'
require_relative '../../status_line/status_file'

module Dude
  module Local
    module Recap
      class Line
        PRE_COMPACT = 'PreCompact'
        NEW_CONTEXT = %w[startup clear compact]

        def initialize(input, block)
          @input = input
          @block = block
        end

        def call
          forget_base if NEW_CONTEXT.include?(@input['source'])
          return compact if @input['hook_event_name'] == PRE_COMPACT

          @block.header
        end

        private

        def forget_base
          home = Dude::StatusLine::StatusFile.home
          status = Dude::StatusLine::StatusFile.load(home)
          bases = status['base']
          return unless bases.is_a?(Hash) && bases.key?(@input['session_id'])

          Dude::StatusLine::StatusFile.save(
            home, status.merge('base' => bases.except(@input['session_id']))
          )
        end

        def compact
          path = @block.path
          return unless path

          merge = Merge.new(@input['transcript_path'])
          merge.locked(path) { record(merge) }
          summary(path)
        end

        def record(merge)
          merge.mark if Writer.new(merge, @block).call
        end

        def summary(path)
          head = "The local at #{path} holds all state."
          riley = Riley.new(path).line
          return "#{head} Keep only this path." unless riley

          "#{head} Keep only the riley below and this path.\n#{riley}"
        end
      end
    end
  end
end
