require 'json'
require 'open3'
require 'timeout'
require_relative 'edits'
require_relative 'minion'
require_relative 'ruling'

module Dude
  class Compact
    class Clean
      PROMPT = "Clean these messages. Remove swearing and useless asks " \
               "(insults with no content, 'wake up', a bare '?', 'Read " \
               "your previous response.', 'KLD: TL;DR.', 'Then what " \
               "sense does this make?', 'Ok, too much.'). Drop such an " \
               "ask: reply with an empty text for it. Fix speech-to-text " \
               "spelling. Keep each message's meaning. The Local block is " \
               "the silo's CLAUDE.local.md. Each input line is N TAB " \
               "message, N the ask's index. Mark R when the human states " \
               "a ruling or spec that the Local does not have yet, else " \
               "mark -. Reply with the same N TAB R or - TAB cleaned " \
               "message for each line. Then reply the line === LOCAL === " \
               "and only the edits to the CLAUDE.local.md, one per line: " \
               "CUT <exact existing line> for each line that is stale, " \
               "replaced by a newer ruling, or done; ADD N for each new " \
               "ruling or spec marked R, N the ask's index. Output " \
               "nothing else after the marker."
      LOCAL_LABEL = 'Local:'
      ASKS_LABEL = 'Asks:'
      LOCAL_MARK = /^=== LOCAL ===\s*$/
      RULING = 'RULING '
      STAMP = /\A[A-Z][a-z]{2} \d{1,2} \d{1,2}:\d{2} [AP]M /
      TIMEOUT = 300
      TAB = "\t"

      def self.cache(transcript)
        name = File.basename(transcript, '.jsonl')
        File.join(File.dirname(transcript), "#{name}.clean.json")
      end

      def initialize(path, local, minion)
        @path = path
        @local = local
        @minion = minion
      end

      def call(entries)
        cache = read
        fresh = entries.reject { |uuid, _| cache.key?(uuid) }
        learned = fresh.empty? ? {} : replies(fresh)
        save(cache, learned)
        entries.filter_map { |uuid, row| text(cache, learned, uuid, row) }
      end

      private

      def text(cache, learned, uuid, row)
        found = cache.fetch(uuid) { learned.fetch(uuid.to_s, entry(ask(row))) }
        body = ask(found['text'].to_s)
        return if body.empty?

        line = "#{row.to_s[STAMP]}#{body}"
        found['ruling'] ? "#{RULING}#{line}" : line
      end

      def ask(row)
        row.to_s.sub(STAMP, '')
      end

      def replies(fresh)
        out, status = Timeout.timeout(TIMEOUT) { run(fresh) }
        status.success? ? answer(out, fresh) : {}
      rescue Timeout::Error, SystemCallError
        {}
      end

      def answer(out, fresh)
        asks, local = out.split(LOCAL_MARK, 2)
        learned = parse(asks.to_s, fresh)
        Edits.new(@local).apply(local.to_s.lines, Ruling.lines(fresh, learned))
        learned
      end

      def parse(out, fresh)
        out.lines.filter_map { |line| reply(line, fresh) }.to_h
      end

      def reply(line, fresh)
        number, flag, body = line.chomp.split(TAB, 3)
        slot = fresh[number.to_i - 1] if number.to_i.positive?
        [slot.first.to_s, entry(body.to_s.strip, flag == 'R')] if slot
      end

      def run(fresh)
        Open3.capture2(
          *@minion.command, stdin_data: input(fresh), chdir: @minion.home
        )
      end

      def input(fresh)
        lines = fresh.map.with_index(1) do |(_, row), number|
          "#{number}#{TAB}#{ask(row)}"
        end
        [PROMPT, LOCAL_LABEL, local_text, ASKS_LABEL, *lines].join("\n")
      end

      def local_text
        @local ? File.read(@local) : ''
      rescue SystemCallError
        ''
      end

      def read
        data = JSON.parse(File.read(@path))
        data.is_a?(Hash) ? data.transform_values { |value| entry(value) } : {}
      rescue JSON::ParserError, SystemCallError
        {}
      end

      def entry(value, ruling = false)
        return value if value.is_a?(Hash)

        { 'text' => value, 'ruling' => ruling }
      end

      def save(cache, learned)
        stored = learned.reject { |uuid, _| uuid.empty? }
        File.write(@path, JSON.generate(cache.merge(stored))) if stored.any?
      end
    end
  end
end
