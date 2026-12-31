require_relative '../../env'
require_relative '../../terminal'
require_relative '../../files'
require_relative '../../usage/price_table'
require_relative '../../usage/tally/cache_store'
require_relative '../../usage/tally/scanner'
require_relative '../help/command'

module Dude
  module Interface
    module Commands
      Command = Help::Command
      class TranscriptCommand < Command
        include Dude::Usage
        include Dude::Usage::Tally

        def self.handle_no_command_error(*)
          Terminal.abort('transcript takes no name')
        end

        def initialize(args = [], opts = {}, config = {},
          scanner: -> { Scanner.new })
          super(args, opts, config)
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
          perform_scan
        rescue StandardError => e
          scan_error(e)
        end

        def perform_scan
          cache = load_cache
          save_scan(cache)
        end

        def load_cache
          cache_store = CacheStore.new
          cache_store.load(PriceTable.new)
        end

        def save_scan(cache)
          scanner = @scanner.call
          paths = Files.glob(File.join(Env.claude, 'projects/**/*.jsonl'))
          scanner.scan(cache, paths, ['5h', '7d'])
          CacheStore.new.save(cache)
          Terminal.puts "scan complete"
        end

        def scan_error(error)
          Terminal.puts "scan error: #{error.message}"
        end

        def drop_lock
          lock_path = File.join(Env.claude, 'dude/usage_cache.json.lock')
          Files.delete(lock_path) if Files.exist?(lock_path)
        end
      end
    end
  end
end
