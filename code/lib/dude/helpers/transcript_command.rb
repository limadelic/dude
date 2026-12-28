require_relative '../env'
require_relative '../terminal'
require_relative '../files'
require_relative 'command'

module Dude
  module Helpers
    class TranscriptCommand < Command
      def self.handle_no_command_error(*)
        Terminal.abort('transcript takes no name')
      end

      def initialize(args = [], opts = {}, config = {}, files: Files,
        scanner: -> { Dude::Transcript::Tally::Scanner.new })
        super(args, opts, config)
        @files = files
        @scanner = scanner
      end

      desc "scan", "Scan transcripts and update usage cache"
      def scan
        scan_once
      end

      private

      def scan_once
        safe_scan
      ensure
        drop_lock
      end

      def safe_scan
        load_files
        perform_scan
      rescue StandardError => e
        scan_error(e)
      end

      def load_files
        require_relative '../transcript/tally/cache_store'
        require_relative '../transcript/tally/scanner'
        require_relative '../status_line/price_table'
      end

      def perform_scan
        cache = load_cache
        save_scan(cache)
      end

      def load_cache
        cache_store = Dude::Transcript::Tally::CacheStore.new
        cache_store.load(Dude::StatusLine::PriceTable.new)
      end

      def save_scan(cache)
        scanner = @scanner.call
        paths = @files.glob(File.join(Env.claude, 'projects/**/*.jsonl'))
        scanner.scan(cache, paths, ['5h', '7d'])
        Dude::Transcript::Tally::CacheStore.new.save(cache)
        Terminal.puts "scan complete"
      end

      def scan_error(error)
        Terminal.puts "scan error: #{error.message}"
      end

      def drop_lock
        lock_path = File.join(Env.claude, 'dude/usage_cache.json.lock')
        @files.delete(lock_path) if @files.exist?(lock_path)
      end
    end
  end
end
