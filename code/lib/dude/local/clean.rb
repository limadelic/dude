require 'json'
require 'open3'
require 'timeout'
require_relative 'edits'
require_relative 'minion'
require_relative 'prompt'

module Dude
  module Local
    class Clean
      LOCAL_LABEL = 'Local:'
      ASKS_LABEL = 'Asks:'
      LOCAL_MARK = /^=== LOCAL ===\s*$/
      STAMP = /\A[A-Z][a-z]{2} \d{1,2} \d{1,2}:\d{2} [AP]M /
      TIMEOUT = 280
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
        learned = learn(cache, entries)
        return unless learned

        save(cache, learned)
        entries.filter_map { |uuid, row| text(cache, learned, uuid, row) }
      end

      private

      def learn(cache, entries)
        fresh = entries.reject { |uuid, _| cache.key?(uuid) }
        fresh.empty? ? {} : replies(fresh)
      end

      def text(cache, learned, uuid, row)
        found = cache.fetch(uuid) { learned.fetch(uuid.to_s, entry(ask(row))) }
        body = ask(found['text'].to_s)
        return if body.empty?

        "#{row.to_s[STAMP]}#{body}"
      end

      def ask(row)
        row.to_s.sub(STAMP, '')
      end

      def replies(fresh)
        out, status = Timeout.timeout(TIMEOUT) { run(fresh) }
        status.success? ? answer(out, fresh) : nil
      rescue Timeout::Error, SystemCallError
        nil
      end

      def answer(out, fresh)
        asks, local = out.split(LOCAL_MARK, 2)
        learned = parse(asks.to_s, fresh)
        return if learned.empty?

        apply_edits(local.to_s, fresh, learned)
        learned
      end

      def apply_edits(local, fresh, learned)
        rulings = fresh.map do |uuid, _|
          entry = learned[uuid.to_s]
          entry['text'] if entry && entry['ruling']
        end
        Edits.new(@local).apply(edit_lines(local, rulings), rulings)
      end

      def edit_lines(local, rulings)
        kept = local.lines.reject { |line| line.strip.start_with?('ADD ') }
        adds = rulings.each_index.select { |index| rulings[index] }
        kept + adds.map { |index| "ADD #{index + 1}" }
      end

      def parse(out, fresh)
        out.lines.filter_map { |line| reply(line, fresh) }.to_h
      end

      def reply(line, fresh)
        number, flag, body = line.chomp.split(TAB, 3)
        slot = fresh[number.to_i - 1] if number.to_i.positive?
        return unless slot

        text = (body.nil? ? flag : body).to_s.strip
        [slot.first.to_s, entry(text, flag != '-')]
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
        [Prompt::PROMPT, LOCAL_LABEL, local_text, ASKS_LABEL, *lines].join("\n")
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
        value.is_a?(Hash) ? value : { 'text' => value, 'ruling' => ruling }
      end

      def save(cache, learned)
        stored = learned.reject { |uuid, _| uuid.empty? }
        File.write(@path, JSON.generate(cache.merge(stored))) if stored.any?
      end
    end
  end
end
