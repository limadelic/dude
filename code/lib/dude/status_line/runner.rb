require 'json'
require_relative 'format'
require_relative 'context_base'
require_relative 'context_percentage'
require_relative 'section_builder'
require_relative 'bar_snapshot'
require_relative '../bar_state'

module Dude
  module StatusLine
    class Runner
      include Dude::StatusLine::Format

      def initialize(json_input, activity: nil,
        window: ENV[ContextPercentage::WINDOW])
        @json = json_input
        @session = (JSON.parse(json_input) rescue default_session)
        @activity = activity
        @window = window
      end

      def run
        line = draw(BarState.new.enabled, tick: true)
        BarSnapshot.save(@session, @json, @window)
        puts line
      rescue StandardError => e
        handle_error(e)
      end

      def draw(names, tick: false)
        SectionBuilder.new(
          @session, @activity, context_percentage, base(tick)
        ).build(names).compact.join(' ')
      end

      private

      def base(tick)
        context = ContextBase.new(@session, context_percentage)
        tick ? context.tick : context.peek
      end

      def default_session
        warn "Error parsing JSON: #{$!.message}"
        {}
      end

      def handle_error(e)
        warn "Error: #{e.message}"
        puts "🧠 [ERROR: #{e.class}]"
      end

      def context_percentage
        @context_percentage ||= ContextPercentage.new(@session, @window).value
      end
    end
  end
end
