require 'json'
require 'open3'
require 'timeout'
require 'tmpdir'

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
               "and its timestamp. Each input line is uuid TAB message. " \
               "Reply with the same uuid TAB cleaned message for each " \
               "line. Output only those lines."
      TIMEOUT = 120
      NEWLINE = "\n"
      TAB = "\t"

      def self.cache(transcript)
        name = File.basename(transcript, '.jsonl')
        File.join(File.dirname(transcript), "#{name}.clean.json")
      end

      def initialize(path)
        @path = path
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
        fresh.empty? ? {} : replies(fresh)
      end

      def text(cache, learned, uuid, row)
        cache.fetch(uuid) { learned.fetch(uuid.to_s, row) }
      end

      def replies(fresh)
        out, status = Timeout.timeout(TIMEOUT) { run(fresh) }
        status.success? ? parse(out, fresh) : {}
      rescue Timeout::Error, SystemCallError
        {}
      end

      def parse(out, fresh)
        sent = fresh.map { |uuid, _| uuid.to_s }
        pairs = out.lines.map { |line| line.chomp.split(TAB, 2) }
        accepted = pairs.select { |uuid, text| accepted?(uuid, text, sent) }
        accepted.to_h { |uuid, text| [uuid, text.strip] }
      end

      def accepted?(uuid, text, sent)
        sent.include?(uuid) && !text.to_s.strip.empty?
      end

      def run(fresh)
        Open3.capture2(*COMMAND, stdin_data: input(fresh), chdir: Dir.tmpdir)
      end

      def input(fresh)
        lines = fresh.map { |uuid, row| "#{uuid}#{TAB}#{row}" }
        [PROMPT, *lines].join(NEWLINE)
      end

      def read
        data = JSON.parse(File.read(@path))
        data.is_a?(Hash) ? data : {}
      rescue JSON::ParserError, SystemCallError
        {}
      end

      def save(cache, learned)
        stored = learned.reject { |uuid, _| uuid.empty? }
        File.write(@path, JSON.generate(cache.merge(stored))) if stored.any?
      end
    end
  end
end
