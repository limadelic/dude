require 'json'
require 'open3'
require 'timeout'
require_relative 'minion'

module Dude
  class Compact
    class Clean
      PROMPT = "Clean these messages. Remove swearing and useless asks " \
               "(insults with no content, 'wake up', a bare '?', 'Read your " \
               "previous response.', 'KLD: TL;DR.', 'Then what sense does " \
               "this make?', 'Ok, too much.'). Drop such an ask: reply " \
               "with an empty text for it. " \
               "Fix speech-to-text spelling. Keep each message's meaning " \
               "and its timestamp. The Local block is the silo's " \
               "CLAUDE.local.md. Each input line is uuid TAB message. Mark " \
               "R when the human states a ruling or spec that the Local " \
               "does not have yet, else mark -. Reply with the same uuid " \
               "TAB R or - TAB cleaned message for each line. Then reply " \
               "the line === LOCAL === and the FULL new CLAUDE.local.md: " \
               "add each new ruling or spec under ## Rulings as " \
               "- the human, <Mon D>: \"<text>\", and remove the lines " \
               "that are stale, replaced by a newer ruling, or done. Keep " \
               "the Riley line and the other lines as they are. Output " \
               "only those lines."
      LOCAL_LABEL = 'Local:'
      ASKS_LABEL = 'Asks:'
      LOCAL_MARK = /^=== LOCAL ===\s*$/
      RULING = 'RULING '
      TIMEOUT = 120
      NEWLINE = "\n"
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
        entry = cache.fetch(uuid) do
          learned.fetch(uuid.to_s, { 'text' => row, 'ruling' => false })
        end
        return if entry['text'].to_s.empty?

        entry['ruling'] ? "#{RULING}#{entry['text']}" : entry['text']
      end

      def replies(fresh)
        out, status = Timeout.timeout(TIMEOUT) { run(fresh) }
        status.success? ? answer(out, fresh) : {}
      rescue Timeout::Error, SystemCallError
        {}
      end

      def answer(out, fresh)
        asks, local = out.split(LOCAL_MARK, 2)
        write(local) if local
        parse(asks.to_s, fresh)
      end

      def write(local)
        text = local.strip
        File.write(@local, "#{text}#{NEWLINE}") if @local && !text.empty?
      end

      def parse(out, fresh)
        sent = fresh.map { |uuid, _| uuid.to_s }
        rows = out.lines.map { |line| line.chomp.split(TAB, 3) }
        rows.select { |uuid, _| sent.include?(uuid) }.to_h do |uuid, flag, text|
          [uuid, entry(text.to_s.strip, flag == 'R')]
        end
      end

      def run(fresh)
        Open3.capture2(
          *@minion.command, stdin_data: input(fresh), chdir: @minion.home
        )
      end

      def input(fresh)
        lines = fresh.map { |uuid, row| "#{uuid}#{TAB}#{row}" }
        [PROMPT, LOCAL_LABEL, local_text, ASKS_LABEL, *lines].join(NEWLINE)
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
