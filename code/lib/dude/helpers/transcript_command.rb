require_relative 'command'

module Dude
  module Helpers
    class TranscriptCommand < Command
      def self.handle_no_command_error(*)
        abort('transcript takes no name')
      end

      desc "scan", "Scan transcripts and update usage cache"
      def scan
        run_scan_with_cleanup
      end

      private

      def run_scan_with_cleanup
        safe_perform_scan
      ensure
        remove_lock_file
      end

      def safe_perform_scan
        load_transcript_dependencies
        perform_scan
      rescue StandardError => e
        handle_scan_error(e)
      end

      def load_transcript_dependencies
        require_relative '../transcript/tally/cache_store'
        require_relative '../transcript/tally/scanner'
        require_relative '../status_line/price_table'
      end

      def perform_scan
        cache = load_cache
        scan_and_save(cache)
      end

      def load_cache
        cache_store = Dude::Transcript::Tally::CacheStore.new
        cache_store.load(Dude::StatusLine::PriceTable.new)
      end

      def scan_and_save(cache)
        scanner = Dude::Transcript::Tally::Scanner.new
        paths = Dir.glob(File.expand_path('~/.claude/**/*.jsonl'))
        scanner.scan(cache, paths, ['5h', '7d'])
        Dude::Transcript::Tally::CacheStore.new.save(cache)
        puts "scan complete"
      end

      def handle_scan_error(error)
        puts "scan error: #{error.message}"
      end

      def remove_lock_file
        lock_path = File.expand_path('~/.claude/dude/usage_cache.json.lock')
        File.delete(lock_path) if File.exist?(lock_path)
      end
    end
  end
end
