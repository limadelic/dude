require 'json'
require_relative 'format'
require_relative 'brain/tokens/base'
require_relative 'brain/tokens/percentage'
require_relative 'section_builder'
require_relative 'bar_snapshot'
require_relative 'requests'
require_relative '../display/bar/state'

module Dude
  module StatusLine
    class Runner
      include Dude::StatusLine::Format

      def initialize(json_input, activity: nil,
        window: ENV[Brain::Tokens::Percentage::WINDOW], log: nil, models: nil,
        bars: BarSnapshot, bar: Display::Bar::State.new,
        sections: SectionBuilder)
        @json = json_input
        @session = (JSON.parse(json_input) rescue no_session)
        @activity, @window, @log, @models = activity, window, log, models
        @bars, @bar, @sections = bars, bar, sections
      end

      def run
        line = draw(@bar.enabled, tick: true)
        @bars.save(
          @session, @json, @window, context.state, models: requests.state
        )
        puts line
      rescue StandardError => e
        handle_error(e)
      end

      def draw(names, tick: false)
        @sections.new(
          @session, @activity, context_pct, base(tick),
          counts(names, tick)
        ).build(names).compact.join(' ')
      end

      private

      def base(tick)
        tick ? context.tick : context.peek
      end

      def counts(names, tick)
        return requests.counts unless tick && names.include?('models')
        return requests.counts unless subscribed?

        requests.tick
      end

      def subscribed?
        Dude::StatusLine::Account.new(@session).subscription?
      end

      def context
        @context ||= Brain::Tokens::Base.new(
          @session, percentage, @log || saved('log')
        )
      end

      def requests
        @requests ||= Requests.new(@session, @models || saved('models'))
      end

      def saved(key)
        saved = @bars.read(@session['session_id'])
        saved.is_a?(Hash) ? saved[key] : nil
      end

      def no_session
        warn "Error parsing JSON: #{$!.message}"
        {}
      end

      def handle_error(e)
        warn "Error: #{e.message}"
        puts "🧠 [ERROR: #{e.class}]"
      end

      def percentage
        @percentage ||= Brain::Tokens::Percentage.new(@session, @window)
      end

      def context_pct
        @context_pct ||= percentage.value
      end
    end
  end
end
