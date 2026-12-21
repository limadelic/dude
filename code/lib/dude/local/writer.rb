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
        attempt(file, rows, '', clock + Runner::LIMIT)
      end

      def attempt(file, rows, hits, deadline)
        return give_up(hits) unless run(file, input(rows, hits), deadline)

        ok, found = check(deadline)
        return true if ok
        return report(found) unless clock < deadline

        attempt(file, rows, found, deadline)
      end

      def give_up(hits)
        hits.empty? ? false : report(hits)
      end

      def run(file, text, deadline)
        feed(file, text)
        bounded(
          minion.command,
          { chdir: minion.home, in: file, out: File::NULL, err: File::NULL },
          deadline
        )
      end

      def feed(file, text)
        file.rewind
        file.truncate(0)
        file.write(text)
        file.rewind
      end

      def report(hits)
        warn "local: eli failed: #{hits.lines.map(&:strip).join('; ')}"
        false
      end

      def check(deadline)
        Tempfile.create('hits') do |out|
          ok = bounded(
            ['eli', '--profile', 'local', @block.path],
            { out: out, err: File::NULL },
            deadline
          )
          out.rewind
          [ok, out.read]
        end
      end

      def bounded(argv, opts, deadline)
        left = deadline - clock
        left.positive? && Runner.new(argv, opts).success?(left)
      end

      def clock
        Process.clock_gettime(Process::CLOCK_MONOTONIC)
      end

      def input(rows, hits)
        [ORDER, *rows, "Local: #{@block.path}", steps, *fix(hits)].join("\n")
      end

      def fix(hits)
        return [] if hits.empty?

        ['Eli hits from the last check, fix each one:', hits]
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
