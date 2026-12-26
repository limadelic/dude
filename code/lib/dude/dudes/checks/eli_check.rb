require_relative '../../eli'
require_relative '../../loops/agents'
require_relative '../../local/resolver'
require_relative 'eli_argv'

module Dude
  module Dudes
    module Checks
      class EliCheck
        SKIP = :skip
        NONE = :none

        def initialize(blocks, roster, agents = Loops::Agents.new)
          @blocks = blocks
          @argv = EliArgv.new(roster)
          @cwds = agents.rows('--all').to_h { |row| [row['name'], row['cwd']] }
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
          path = path_of(name)
          return Dude::Eli.check(@argv.call(name, path)) if exists?(path)

          name.match?(Local::Resolver::FORK) ? SKIP : NONE
        end

        def exists?(path) = path && File.exist?(path)

        def path_of(name)
          input = { 'name' => name, 'cwd' => @cwds[name] }
          Local::Resolver.new(input, "#{Dir.home}/.claude").path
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
