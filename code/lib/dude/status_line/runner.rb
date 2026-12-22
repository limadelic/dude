require 'json'
require_relative 'format'
require_relative '../dudes/dudes'
require_relative 'context_percentage'
require_relative 'dudes'
require_relative 'section_builder'

module Dude
  module StatusLine
    class Runner
      include Dude::StatusLine::Format

      def initialize(json_input, activity: nil, dudes: nil, cwd: Dir.pwd)
        @session = (JSON.parse(json_input) rescue default_session)
        @activity, @dudes, @cwd = activity, dudes, cwd
      end

      def run
        dudes = create_dudes_instance
        puts build_status_line(dudes, dudes.tick)
      rescue StandardError => e
        handle_error(e)
      end

      private

      def default_session
        warn "Error parsing JSON: #{$!.message}"
        {}
      end

      def create_dudes_instance
        Dude::StatusLine::Dudes.new(
          @session, dudes_list, @cwd, context_percentage
        )
      end

      def dudes_list
        @dudes_list ||= @dudes || load_dudes
      end

      def handle_error(e)
        warn "Error: #{e.message}"
        puts "🧠 [ERROR: #{e.class}]"
      end

      def context_percentage
        @context_percentage ||= Dude::StatusLine::ContextPercentage.new(@session).value
      end

      def build_status_line(dudes_instance, base_pct)
        sections = SectionBuilder.new(
          @session, @activity,
          context_percentage, base_pct
        ).build
        [*sections.compact, dudes_instance.to_s].compact.join(' ')
      end

      def load_dudes
        Dude::Dudes::Dudes.new.all
      end
    end
  end
end
