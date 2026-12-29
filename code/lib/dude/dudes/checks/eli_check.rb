require_relative '../../eli'
require_relative '../../local/resolver'
require_relative 'eli_argv'
require_relative 'paths'

module Dude
  module Dudes
    def self.eli_check(...) = Checks.eli_check(...)

    module Checks
      def self.eli_check(...) = EliCheck.new(...)

      class EliCheck
        FORK = Local::Resolver::FORK
        SKIP = :skip
        NONE = :none

        def initialize(blocks, roster, paths = Paths.new, eli = Dude.eli)
          @blocks = blocks
          @argv = EliArgv.new(roster)
          @paths = paths
          @eli = eli
        end

        def lines
          return ['0 dudes'] if total.zero?

          [*shown, summary]
        end

        def failed?
          failing.any?
        end

        private

        def results
          @results ||= items.map do |header, name, line|
            [header, line, check(name)]
          end
        end

        def items
          @blocks.flat_map do |header, pairs|
            pairs.map { |name, line| [header, name, line] }
          end
        end

        def check(name)
          path = @paths.of(name)
          return @eli.check(@argv.call(name, path)) if path

          name.match?(FORK) ? SKIP : NONE
        end

        def failing
          results.select { |_, _, outcome|
            outcome.is_a?(Array) && outcome.any?
          }
        end

        def shown
          failing.group_by(&:first).flat_map do |header, rows|
            lines = rows.flat_map { |_, line, hits| [line, *indent(hits)] }
            [header, *lines].compact
          end
        end

        def indent(hits) = hits.map { |hit| "    #{hit}" }

        def summary
          text = "#{failing.size} of #{total} fail"
          return text if missing.zero?

          "#{text}, #{missing} #{missing == 1 ? 'has' : 'have'} no local"
        end

        def total = results.count { |_, _, outcome| outcome != SKIP }

        def missing = results.count { |_, _, outcome| outcome == NONE }
      end
    end
  end
end
