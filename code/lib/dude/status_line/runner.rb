require 'json'
require_relative 'format'
require_relative 'context_base'
require_relative 'context_percentage'
require_relative 'section_builder'
require_relative '../bar_state'

module Dude
  module StatusLine
    class Runner
      include Dude::StatusLine::Format

      def initialize(json_input, activity: nil)
        @session = (JSON.parse(json_input) rescue default_session)
        @activity = activity
      end

      def run
        base_pct = ContextBase.new(@session, context_percentage).tick
        puts build_status_line(base_pct)
      rescue StandardError => e
        handle_error(e)
      end

      private

      def default_session
        warn "Error parsing JSON: #{$!.message}"
        {}
      end

      def handle_error(e)
        warn "Error: #{e.message}"
        puts "🧠 [ERROR: #{e.class}]"
      end

      def context_percentage
        @context_percentage ||= Dude::StatusLine::ContextPercentage.new(@session).value
      end

      def build_status_line(base_pct)
        SectionBuilder.new(
          @session, @activity,
          context_percentage, base_pct
        ).build(BarState.new.enabled).compact.join(' ')
      end
    end
  end
end
