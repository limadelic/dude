require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/transcript/tally/scanner'

module Dude
  module Transcript
    module Tally
      describe Scanner do
        let(:sut) { described_class.new(usage:, extractor:) }
        let(:usage) { Object.new }
        let(:extractor) { Object.new }
        let(:now) { Time.at(mtime) }
        let(:cache) { Object.new }
        let(:handle) { Object.new }
        let(:scan) { sut.scan(cache, paths, windows) }

        let(:file_path) { '/path/to/transcript.jsonl' }
        let(:paths) { [file_path] }
        let(:windows) { %w[5h] }
        let(:session_id) { 'sess-123' }
        let(:mtime) { 1000 }
        let(:cached_state) { nil }
        let(:stat) do
          Object.new.tap do |s|
            stub(s).mtime { Time.at(mtime + 0.5) }
            stub(s).size { file_size }
          end
        end

        let(:line_1) { json_line('2025-01-01T10:00:00Z', 'msg-1', 100) }
        let(:line_2) { json_line('2025-01-02T10:00:00Z', 'msg-2', 200) }
        let(:file_content) { "#{line_1}\n#{line_2}\n" }
        let(:content) { file_content }
        let(:file_size) { file_content.bytesize }

        let(:parse_1) { first_record.merge(session: 'line-sess') }
        let(:parse_2) { last_record.merge(session: 'line-sess') }
        let(:first_record) do
          {
            id: 'msg-1', model: 'claude-opus-5',
            usage: { 'input_tokens' => 100 },
            epoch: 1_735_737_600, session: session_id
          }
        end
        let(:last_record) do
          {
            id: 'msg-2', model: 'claude-opus-5',
            usage: { 'input_tokens' => 200 },
            epoch: 1_735_824_000, session: session_id
          }
        end

        def json_line(timestamp, id, tokens)
          JSON.generate(
            timestamp:, message: {
              id:, model: 'claude-opus-5',
              usage: { input_tokens: tokens }
            }, sessionId: session_id
          )
        end

        before do
          stub(Clock).now { now }
          stub(Files).stat(file_path) { stat }
          stub(handle).read { content }
          stub(usage).parse(line_1) { parse_1&.dup }
          stub(usage).parse(line_2) { parse_2&.dup }
          stub(extractor).call(file_path) { session_id }
          stub(cache).file_state(file_path) { cached_state }
        end

        describe '#scan' do
          context 'with no cached state' do
            before do
              stub(Files).open(file_path, 'rb') { |&block| block.call(handle) }
              stub(cache).add('5h', last_record)
              stub(cache).mark_file(file_path, mtime, file_size)
              mock(cache).add('5h', first_record)
            end

            it('adds the first line to the 5h window') { scan }
          end

          context 'with no cached state, second line' do
            before do
              stub(Files).open(file_path, 'rb') { |&block| block.call(handle) }
              stub(cache).add('5h', first_record)
              stub(cache).mark_file(file_path, mtime, file_size)
              mock(cache).add('5h', last_record)
            end

            it('adds the second line to the 5h window') { scan }
          end

          context 'with both windows' do
            let(:windows) { %w[5h week] }

            before do
              stub(Files).open(file_path, 'rb') { |&block| block.call(handle) }
              mock(cache).add('5h', first_record)
              mock(cache).add('week', first_record)
              stub(cache).add('5h', last_record)
              stub(cache).add('week', last_record)
              stub(cache).mark_file(file_path, mtime, file_size)
            end

            it('adds each line to every window') { scan }
          end

          context 'with no cached state, first line, week window' do
            let(:windows) { %w[week] }

            before do
              stub(Files).open(file_path, 'rb') { |&block| block.call(handle) }
              stub(cache).add('week', last_record)
              stub(cache).mark_file(file_path, mtime, file_size)
              mock(cache).add('week', first_record)
            end

            it('adds the first line to the week window') { scan }
          end

          context 'with no cached state, second line, week window' do
            let(:windows) { %w[week] }

            before do
              stub(Files).open(file_path, 'rb') { |&block| block.call(handle) }
              stub(cache).add('week', first_record)
              stub(cache).mark_file(file_path, mtime, file_size)
              mock(cache).add('week', last_record)
            end

            it('adds the second line to the week window') { scan }
          end

          context 'with no cached state, stored state' do
            before do
              stub(Files).open(file_path, 'rb') { |&block| block.call(handle) }
              stub(cache).add('5h', first_record)
              stub(cache).add('5h', last_record)
              mock(cache).mark_file(file_path, 1000, file_size)
            end

            it('stores the Integer mtime and the size after the last line') do
              scan
            end
          end

          context 'when the cached mtime is current' do
            let(:cached_state) { [1000, file_size] }

            before { dont_allow(cache).add }

            it('adds nothing when the cached mtime is current') { scan }
          end

          context 'when the cached mtime is current, no open' do
            let(:cached_state) { [1000, file_size] }

            before { dont_allow(Files).open(file_path, 'rb') }

            it('does not read the file') { scan }
          end

          context 'when the file is older than seven days' do
            let(:now) { Time.at(mtime + 7 * 24 * 3600 + 1) }

            before { dont_allow(Files).open(file_path, 'rb') }

            it('does not open the file') { scan }
          end

          context 'when the file is six days old' do
            let(:now) { Time.at(mtime + 6 * 24 * 3600) }

            before do
              stub(cache).add('5h', first_record)
              stub(cache).add('5h', last_record)
              stub(cache).mark_file(file_path, mtime, file_size)
              mock(Files).open(file_path, 'rb') { |&block| block.call(handle) }
            end

            it('opens the file') { scan }
          end

          context 'when the cached mtime is current and the size grew' do
            let(:cached_state) { [1000, 100] }
            let(:file_size) { 150 }
            let(:content) { "#{line_2}\n" }

            before do
              stub(Files).open(file_path, 'rb') { |&block| block.call(handle) }
              mock(handle).seek(100)
              stub(cache).add('5h', last_record)
              mock(cache).mark_file(file_path, 1000, 100 + content.bytesize)
            end

            it('reads the lines after the cached size in the same second') do
              scan
            end
          end

          context 'when the file mtime changed' do
            let(:cached_state) { [900, 100] }

            before do
              stub(Files).open(file_path, 'rb') { |&block| block.call(handle) }
              mock(handle).seek(100)
              stub(cache).add('5h', first_record)
              stub(cache).add('5h', last_record)
              stub(cache).mark_file(file_path, mtime, 100 + file_size)
            end

            it('reads from the cached offset') { scan }
          end

          context 'when the file is smaller than the cached offset' do
            let(:cached_state) { [900.0, 5000] }

            before do
              stub(Files).open(file_path, 'rb') { |&block| block.call(handle) }
              mock(cache).add('5h', first_record)
              stub(cache).add('5h', last_record)
              stub(cache).mark_file(file_path, mtime, file_size)
            end

            it('starts from the beginning') { scan }
          end

          context(
            'when the file is smaller than the cached offset, stored state'
          ) do
            let(:cached_state) { [900.0, 5000] }

            before do
              stub(Files).open(file_path, 'rb') { |&block| block.call(handle) }
              stub(cache).add('5h', first_record)
              stub(cache).add('5h', last_record)
              mock(cache).mark_file(file_path, mtime, file_size)
            end

            it('stores the reset offset') { scan }
          end

          context 'when the file is smaller than the cached offset, no seek' do
            let(:cached_state) { [900.0, 5000] }

            before do
              stub(Files).open(file_path, 'rb') { |&block| block.call(handle) }
              dont_allow(handle).seek
              stub(cache).add('5h', first_record)
              stub(cache).add('5h', last_record)
              stub(cache).mark_file(file_path, mtime, file_size)
            end

            it('does not seek') { scan }
          end

          context 'when no line parses' do
            let(:parse_1) { nil }
            let(:parse_2) { nil }

            before do
              stub(Files).open(file_path, 'rb') { |&block| block.call(handle) }
              dont_allow(cache).add
              stub(cache).mark_file(file_path, mtime, file_size)
            end

            it('adds nothing when no line parses') { scan }
          end

          context 'with multibyte UTF-8 characters' do
            let(:line_1) { '{"msg":"🌞"}' }
            let(:parse_1) { nil }

            before do
              stub(Files).open(file_path, 'rb') { |&block| block.call(handle) }
              stub(cache).add('5h', last_record)
              mock(cache).mark_file(file_path, mtime, file_size)
            end

            it('stores the byte offset past the multibyte line') { scan }
          end

          context 'with byte offset resume' do
            let(:cached_state) { [900.0, line_1.bytesize + 1] }
            let(:content) { "#{line_2}\n" }

            before do
              stub(Files).open(file_path, 'rb') { |&block| block.call(handle) }
              mock(handle).seek(line_1.bytesize + 1)
              mock(cache).add('5h', last_record)
              stub(cache).mark_file(file_path, mtime, file_size)
            end

            it('adds only the new record') { scan }
          end

          context 'when the cached offset is the file size' do
            let(:cached_state) { [900.0, file_size] }
            let(:content) { '' }

            before do
              stub(Files).open(file_path, 'rb') { |&block| block.call(handle) }
              mock(handle).seek(file_size)
            end

            it('reads from the file size') { scan }
          end

          context 'with an empty line' do
            let(:file_content) { "#{line_1}\n\n#{line_2}\n" }

            before do
              stub(Files).open(file_path, 'rb') { |&block| block.call(handle) }
              dont_allow(usage).parse('')
              stub(cache).add('5h', first_record)
              stub(cache).add('5h', last_record)
              stub(cache).mark_file(file_path, mtime, file_size)
            end

            it('skips the empty line') { scan }
          end

          context 'with invalid UTF-8 bytes in a line' do
            let(:file_content) { "\xA9\"}\n".b }

            before do
              stub(Files).open(file_path, 'rb') { |&block| block.call(handle) }
              mock(usage).parse("\uFFFD\"}") { nil }
              stub(cache).mark_file(file_path, mtime, file_size)
            end

            it('parses the scrubbed line') { scan }
          end

          context 'with the default files' do
            let(:sut) { described_class.new(usage:, extractor:) }

            before do
              mock(Files).stat(file_path) { stat }
              mock(Files).open(file_path, 'rb') { |&block| block.call(handle) }
              stub(cache).add('5h', first_record)
              stub(cache).add('5h', last_record)
              stub(cache).mark_file(file_path, mtime, file_size)
            end

            it('reads the file with File') { scan }
          end

          context 'with the default usage' do
            let(:sut) { described_class.new(extractor:) }

            before do
              stub(Files).open(file_path, 'rb') { |&block| block.call(handle) }
              mock(TranscriptUsage).new { usage }
              stub(cache).add('5h', first_record)
              stub(cache).add('5h', last_record)
              stub(cache).mark_file(file_path, mtime, file_size)
            end

            it('parses with the transcript usage') { scan }
          end

          context 'with the default extractor' do
            let(:sut) { described_class.new(usage:) }

            before do
              stub(Files).open(file_path, 'rb') { |&block| block.call(handle) }
              mock(SessionIdExtractor).new { extractor }
              stub(cache).add('5h', first_record)
              stub(cache).add('5h', last_record)
              stub(cache).mark_file(file_path, mtime, file_size)
            end

            it('names the session with the extractor') { scan }
          end

          context 'when the file does not exist' do
            let(:missing_path) { '/nonexistent/file.jsonl' }
            let(:paths) { [missing_path, file_path] }

            before do
              stub(Files).open(file_path, 'rb') { |&block| block.call(handle) }
              stub(Files).stat(missing_path) { raise Files::Gone }
              stub(cache).add('5h', first_record)
              stub(cache).add('5h', last_record)
              mock(cache).mark_file(file_path, mtime, file_size)
            end

            it('continues with the next file') { scan }
          end

          context 'when the file does not exist, not opened' do
            let(:missing_path) { '/nonexistent/file.jsonl' }
            let(:paths) { [missing_path] }

            before do
              stub(Files).stat(missing_path) { raise Files::Gone }
              dont_allow(Files).open(missing_path, 'rb')
            end

            it('does not open the missing file') { scan }
          end

          context 'with multiple files' do
            let(:other_path) { '/path/to/other.jsonl' }
            let(:paths) { [file_path, other_path] }
            let(:stat_2) do
              Object.new.tap do |s|
                stub(s).mtime { Time.at(1001.0) }
                stub(s).size { 500 }
              end
            end
            let(:handle_2) { Object.new }

            before do
              stub(Files).open(file_path, 'rb') { |&block| block.call(handle) }
              stub(Files).stat(other_path) { stat_2 }
              stub(Files).open(other_path, 'rb') do |&block|
                block.call(handle_2)
              end
              stub(handle_2).read { "#{line_1}\n" }
              stub(extractor).call(other_path) { 'sess-456' }
              stub(cache).file_state(other_path) { nil }
              stub(cache).add('5h', first_record)
              stub(cache).add('5h', last_record)
              stub(cache).add('5h', first_record.merge(session: 'sess-456'))
              stub(cache).mark_file(file_path, mtime, file_size)
              mock(cache).mark_file(other_path, 1001, line_1.bytesize + 1)
            end

            it('stores the state of the second file') { scan }
          end

          context 'when the cached offset is inside a character' do
            let(:cached_state) { [900.0, 5] }
            let(:content) { "\xA9\"}\n".b + line_2 + "\n" }

            before do
              stub(Files).open(file_path, 'rb') { |&block| block.call(handle) }
              mock(handle).seek(5)
              stub(usage).parse("\uFFFD\"}") { nil }
              mock(cache).add('5h', last_record)
              stub(cache).mark_file(file_path, mtime, 5 + content.bytesize)
            end

            it('adds the complete line after the broken one') { scan }
          end

          context(
            'when the cached offset is inside a character, stored state'
          ) do
            let(:cached_state) { [900.0, 5] }
            let(:content) { "\xA9\"}\n".b + line_2 + "\n" }

            before do
              stub(Files).open(file_path, 'rb') { |&block| block.call(handle) }
              stub(handle).seek(5)
              stub(usage).parse("\uFFFD\"}") { nil }
              stub(cache).add('5h', last_record)
              mock(cache).mark_file(file_path, mtime, 5 + content.bytesize)
            end

            it('stores the offset after the last line') { scan }
          end

          context 'with incomplete line at end of file' do
            let(:file_content) { "#{line_1}\n#{line_2}" }

            before do
              stub(Files).open(file_path, 'rb') { |&block| block.call(handle) }
              stub(cache).add('5h', first_record)
              stub(cache).mark_file(file_path, mtime, line_1.bytesize + 1)
              dont_allow(cache).add('5h', last_record)
            end

            it('does not add the incomplete line') { scan }
          end

          context 'with incomplete line at end of file, complete line' do
            let(:file_content) { "#{line_1}\n#{line_2}" }

            before do
              stub(Files).open(file_path, 'rb') { |&block| block.call(handle) }
              mock(cache).add('5h', first_record)
              stub(cache).mark_file(file_path, mtime, line_1.bytesize + 1)
            end

            it('adds the complete line') { scan }
          end

          context 'with incomplete line at end of file, stored state' do
            let(:file_content) { "#{line_1}\n#{line_2}" }

            before do
              stub(Files).open(file_path, 'rb') { |&block| block.call(handle) }
              stub(cache).add('5h', first_record)
              mock(cache).mark_file(file_path, mtime, line_1.bytesize + 1)
            end

            it('stores the offset at the last newline') { scan }
          end

          context 'with no newline at all' do
            let(:file_content) { line_1 }

            before do
              stub(Files).open(file_path, 'rb') { |&block| block.call(handle) }
              dont_allow(cache).mark_file
            end

            it('stores no state') { scan }
          end
        end
      end
    end
  end
end
