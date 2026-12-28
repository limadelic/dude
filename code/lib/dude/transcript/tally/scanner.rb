require_relative 'cache'
require_relative '../transcript_usage'
require_relative '../session_id_extractor'
require_relative '../../clock'
require_relative '../../files'

module Dude
  module Transcript
    def self.scanner(...) = Tally.scanner(...)

    module Tally
      def self.scanner(...) = Scanner.new(...)

      class Scanner
        Gone = Files::Gone

        MAX_AGE = 7 * 24 * 3600

        def initialize(usage: TranscriptUsage.new,
          extractor: SessionIdExtractor.new)
          @usage = usage
          @extractor = extractor
        end

        def scan(cache, paths, windows)
          @windows = windows
          @cache = cache

          paths.each { |path| scan_file(path) }
        end

        private

        def scan_file(path)
          stat = Files.stat(path)
          return if too_old?(stat) || should_skip?(path, stat)

          offset = offset_of(@cache.file_state(path), stat.size)
          process(path, read_from(path, offset), offset, stat.mtime.to_i)
        rescue Gone
        end

        def too_old?(stat)
          Clock.now - stat.mtime > MAX_AGE
        end

        def should_skip?(path, stat)
          cached = @cache.file_state(path)
          cached && cached == [stat.mtime.to_i, stat.size]
        end

        def process(path, content, start_offset, mtime)
          last_newline = content.rindex("\n")
          return if last_newline.nil?

          add_lines(path, content, start_offset, mtime, last_newline)
        end

        def add_lines(path, content, start_offset, mtime, last_newline)
          lines = lines_of(content[0..last_newline])
          session = @extractor.call(path)
          lines.each { |line| process_line(line, session) }
          @cache.mark_file(path, mtime, start_offset + last_newline + 1)
        end

        def lines_of(content)
          content.force_encoding('UTF-8').scrub.split("\n").reject(&:empty?)
        end

        def process_line(line, session)
          record = @usage.parse(line)
          return unless record

          record[:session] = session
          @windows.each { |w| @cache.add(w, record) }
        end

        def offset_of(cached_state, current_size)
          return 0 unless cached_state && current_size >= cached_state[1]

          cached_state[1]
        end

        def read_from(path, offset)
          Files.open(path, 'rb') do |f|
            f.seek(offset) if offset > 0
            f.read.b
          end
        end
      end
    end
  end
end
