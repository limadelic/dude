require 'tempfile'
require_relative 'agents'
require_relative 'minion'
require_relative 'runner'

module Dude
  module Local
    class Writer
      ORDER = 'Merge these new words into the local. Keep every ruling ' \
        'that they do not end. Write clean words, with no swearing.'

      def initialize(input, merge, block)
        @input = input
        @merge = merge
        @block = block
      end

      def call
        rows = @merge.rows
        return false if rows.empty? || !@block.writable?

        write(rows)
      rescue SystemCallError
        false
      end

      private

      def write(rows)
        Tempfile.create('local') { |file| stage(file, rows) }
      end

      def stage(file, rows)
        file.write(input(rows))
        file.rewind
        deadline = clock + Runner::LIMIT
        run(file, deadline) && check(deadline)
      end

      def run(file, deadline)
        bounded(
          minion.command,
          { chdir: minion.home, in: file, out: File::NULL, err: File::NULL },
          deadline
        )
      end

      def check(deadline)
        bounded(
          ['eli', '--profile', 'local', @block.path],
          { out: File::NULL, err: File::NULL },
          deadline
        )
      end

      def bounded(argv, opts, deadline)
        left = deadline - clock
        left.positive? && Runner.new(argv, opts).success?(left)
      end

      def clock
        Process.clock_gettime(Process::CLOCK_MONOTONIC)
      end

      def input(rows)
        [ORDER, *rows, "Local: #{@block.path}", steps].join("\n")
      end

      def steps
        "Run `eli --rules local` to read the rules. Write the local. " \
          "Then run `eli --profile local #{@block.path}` until it exits 0."
      end

      def minion
        @minion ||= build_minion
      end

      def build_minion
        row = agent_row
        known?(row) ? Minion.new(row['name'], row['cwd']) : Minion.new
      end

      def agent_row
        Agents.new.by_session(@input['session_id'])
      rescue Agents::Error
        nil
      end

      def known?(row)
        row && row['name'] && row['cwd']
      end
    end
  end
end
