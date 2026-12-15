require 'json'
require 'open3'
require 'timeout'
require 'tmpdir'
require_relative 'rulings'

module Dude
  class Compact
    class Clean
      COMMAND = [
        'env', '-u', 'ANTHROPIC_MODEL', '-u', 'CLAUDE_CODE_SUBAGENT_MODEL',
        'claude', '-p', '--model', 'haiku', '--tools', ''
      ]
      PROMPT = "Clean these messages. Remove swearing and useless asks " \
               "(insults with no content, 'wake up', a bare '?'). " \
               "Fix speech-to-text spelling. Keep each message's meaning " \
               "and its timestamp. The Local block is the silo's " \
               "CLAUDE.local.md: the rulings and specs it already has. " \
               "Each input line is uuid TAB message. Mark R when the " \
               "human states a ruling or spec that the Local does not " \
               "have yet, else mark -. Reply with the same uuid TAB R or " \
               "- TAB cleaned message for each line. Output only those lines."
      LOCAL_LABEL = 'Local:'
      ASKS_LABEL = 'Asks:'
      RULING = 'RULING '
      TIMEOUT = 120
      NEWLINE = "\n"
      TAB = "\t"

      def self.cache(transcript)
        name = File.basename(transcript, '.jsonl')
        File.join(File.dirname(transcript), "#{name}.clean.json")
      end

      def initialize(path, local = nil)
        @path = path
        @local = local
      end

      def call(entries)
        cache = read
        learned = learn(cache, entries)
        save(cache, learned)
        entries.map { |uuid, row| text(cache, learned, uuid, row) }
      end

      private

      def learn(cache, entries)
        fresh = entries.reject { |uuid, _| cache.key?(uuid) }
        return {} if fresh.empty?

        learned = replies(fresh)
        Rulings.new(@local).add(fresh, learned)
        learned
      end

      def text(cache, learned, uuid, row)
        entry = cache.fetch(uuid) do
          learned.fetch(uuid.to_s, { 'text' => row, 'ruling' => false })
        end
        entry['ruling'] ? "#{RULING}#{entry['text']}" : entry['text']
      end

      def replies(fresh)
        out, status = Timeout.timeout(TIMEOUT) { run(fresh) }
        status.success? ? parse(out, fresh) : {}
      rescue Timeout::Error, SystemCallError
        {}
      end

      def parse(out, fresh)
        sent = fresh.map { |uuid, _| uuid.to_s }
        pairs = out.lines.map { |line| line.chomp.split(TAB, 3) }
        pairs.select { |uuid, _, text| accepted?(uuid, text, sent) }
          .to_h { |uuid, flag, text| [uuid, entry(text.strip, flag == 'R')] }
      end

      def accepted?(uuid, text, sent)
        sent.include?(uuid) && !text.to_s.strip.empty?
      end

      def run(fresh)
        Open3.capture2(*COMMAND, stdin_data: input(fresh), chdir: Dir.tmpdir)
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
