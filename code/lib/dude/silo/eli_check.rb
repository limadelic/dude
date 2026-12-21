require_relative '../eli'
require_relative '../loops/agents'
require_relative '../local/resolver'
require_relative 'parentage'

module Dude
  module Silo
    class EliCheck
      THREADS = 8
      SKIP = :skip
      NONE = :none

      def initialize(blocks, roster = {}, agents = Loops::Agents.new)
        @blocks = blocks
        @roster = roster
        @cwds = agents.rows('--all').to_h { |row| [row['name'], row['cwd']] }
      end

      def lines
        return ['0 silos'] if total.zero?

        [*shown, summary]
      end

      def failed?
        failing.any?
      end

      private

      def results
        @results ||= items.each_slice(THREADS).flat_map do |slice|
          slice.map do |header, name, line|
            Thread.new { [header, line, check(name)] }
          end.map(&:value)
        end
      end

      def items
        @blocks.flat_map do |header, pairs|
          pairs.map { |name, line| [header, name, line] }
        end
      end

      def check(name)
        path = path_of(name)
        return Dude::Eli.check(argv(name, path)) if path && File.exist?(path)

        name.match?(Local::Resolver::FORK) ? SKIP : NONE
      end

      def argv(name, path)
        Dude::Eli.argv(path, Parentage.new(@roster).local_word(name))
      end

      def path_of(name)
        input = { 'name' => name, 'cwd' => @cwds[name] }
        Local::Resolver.new(input, "#{Dir.home}/.claude").path
      end

      def failing
        results.select { |_, _, outcome| outcome.is_a?(Array) && outcome.any? }
      end

      def shown
        failing.group_by(&:first).flat_map do |header, rows|
          [header, *rows.flat_map { |_, line, hits| [line, *indent(hits)] }]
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
