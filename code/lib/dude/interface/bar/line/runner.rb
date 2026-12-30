require 'json'
require_relative '../../../env'
require_relative '../../../terminal'
require_relative 'format'
require_relative 'tokens/base'
require_relative 'tokens/percentage'
require_relative 'section_builder'
require_relative '../snapshot'
require_relative '../../../claude/account'
require_relative '../../../usage/requests'
require_relative '../state'

module Dude
  module Interface
    class Bar
      module Line
        class Runner
          include Format
          include Tokens
          Account = Claude::Account
          Bar = Interface::Bar
          State = Bar::State
          Snapshot = Bar::Snapshot
          Requests = Usage::Requests
          WINDOW = Percentage::WINDOW

          def initialize(json_input,
            window: Env[WINDOW], log: nil, models: nil,
            bars: Snapshot, bar: State.new, sections: SectionBuilder)
            @json = json_input
            @session = (JSON.parse(json_input) rescue no_session)
            @window, @log, @models = window, log, models
            @bars, @bar, @sections = bars, bar, sections
          end

          def run
            line = draw(@bar.enabled, tick: true)
            @bars.save(
              @session, @json, @window, context.state, models: requests.state
            )
            Terminal.puts line
          rescue StandardError => e
            handle_error(e)
          end

          def draw(names, tick: false)
            @sections.new(
              @session, context_pct, base(tick),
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
            Account.new(@session).subscription?
          end

          def context
            @context ||= Base.new(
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
            Terminal.warn "Error parsing JSON: #{$!.message}"
            {}
          end

          def handle_error(e)
            Terminal.warn "Error: #{e.message}"
            Terminal.puts "🧠 [ERROR: #{e.class}]"
          end

          def percentage
            Percentage.new(@session, @window)
          end

          def context_pct
            percentage.value
          end
        end
      end
    end
  end
end
