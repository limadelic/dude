require_relative '../../spec_helper'
require_relative '../../../lib/dude/transcript/tally/scanner'

describe Dude::Transcript::Tally::Scanner do
  include RR::DSL

  let(:sut) { described_class.new(files:, usage:, extractor:) }
  let(:files) { Object.new }
  let(:usage) { Object.new }
  let(:extractor) { Object.new }
  let(:cache) { Object.new }
  let(:handle) { Object.new }
  let(:scan) { sut.scan(cache, paths, windows) }

  let(:file_path) { '/path/to/transcript.jsonl' }
  let(:paths) { [file_path] }
  let(:windows) { %w[5h week] }
  let(:session_id) { 'sess-123' }
  let(:mtime) { 1000.0 }
  let(:cached) { nil }
  let(:stat) do
    Object.new.tap do |s|
      stub(s).mtime { Time.at(mtime) }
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
      id: 'msg-1', model: 'claude-opus-5', usage: { 'input_tokens' => 100 },
      epoch: 1_735_737_600, session: session_id
    }
  end
  let(:last_record) do
    {
      id: 'msg-2', model: 'claude-opus-5', usage: { 'input_tokens' => 200 },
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
    stub(files).stat(file_path) { stat }
    stub(files).open(file_path, 'rb') { |&block| block.call(handle) }
    stub(handle).read { content }
    stub(handle).seek { 0 }
    stub(usage).parse { nil }
    stub(usage).parse(line_1) { parse_1&.dup }
    stub(usage).parse(line_2) { parse_2&.dup }
    stub(extractor).call(file_path) { session_id }
    stub(cache).file_state(file_path) { cached }
    stub(cache).set_file_state { nil }
    stub(cache).add { nil }
  end

  describe '#scan' do
    context 'with no cached state' do
      before { mock(cache).add('5h', first_record) }

      it('adds the first line to the 5h window') { scan }
    end

    context 'with no cached state, second line' do
      before { mock(cache).add('week', last_record) }

      it('adds the second line to the week window') { scan }
    end

    context 'with no cached state, first line, week window' do
      before { mock(cache).add('week', first_record) }

      it('adds the first line to the week window') { scan }
    end

    context 'with no cached state, second line, 5h window' do
      before { mock(cache).add('5h', last_record) }

      it('adds the second line to the 5h window') { scan }
    end

    context 'with no cached state, stored state' do
      before { mock(cache).set_file_state(file_path, is_a(Float), file_size) }

      it('stores the Float mtime and the size after the last line') { scan }
    end

    context 'when the cached mtime equals the file mtime' do
      let(:cached) { [mtime, 100] }

      before { dont_allow(cache).add }

      it('adds nothing') { scan }
    end

    context 'when the cached mtime equals the file mtime, file' do
      let(:cached) { [mtime, 100] }

      before { dont_allow(files).open(file_path, 'rb') }

      it('does not read the file') { scan }
    end

    context 'when the file mtime changed' do
      let(:cached) { [900.0, 100] }

      before { mock(handle).seek(100) }

      it('reads from the cached offset') { scan }
    end

    context 'when the file is smaller than the cached offset' do
      let(:cached) { [900.0, 5000] }

      before { mock(cache).add('5h', first_record) }

      it('starts from the beginning') { scan }
    end

    context 'when the file is smaller than the cached offset, stored state' do
      let(:cached) { [900.0, 5000] }

      before { mock(cache).set_file_state(file_path, mtime, file_size) }

      it('stores the reset offset') { scan }
    end

    context 'when the file is smaller than the cached offset, no seek' do
      let(:cached) { [900.0, 5000] }

      before { dont_allow(handle).seek }

      it('does not seek') { scan }
    end

    context 'when no line parses' do
      let(:parse_1) { nil }
      let(:parse_2) { nil }

      before { dont_allow(cache).add }

      it('adds nothing') { scan }
    end

    context 'with multibyte UTF-8 characters' do
      let(:line_1) { '{"msg":"🌞"}' }
      let(:parse_1) { nil }

      before { mock(cache).set_file_state(file_path, mtime, file_size) }

      it('stores the byte offset past the multibyte line') { scan }
    end

    context 'with byte offset resume' do
      let(:cached) { [900.0, line_1.bytesize + 1] }
      let(:content) { "#{line_2}\n" }

      before { mock(cache).add('week', last_record) }

      it('adds only the new record') { scan }
    end

    context 'when the cached offset is the file size' do
      let(:cached) { [900.0, file_size] }
      let(:content) { '' }

      before { mock(handle).seek(file_size) }

      it('reads from the file size') { scan }
    end

    context 'with an empty line' do
      let(:file_content) { "#{line_1}\n\n#{line_2}\n" }

      before { dont_allow(usage).parse('') }

      it('skips the empty line') { scan }
    end

    context 'with invalid UTF-8 bytes in a line' do
      let(:file_content) { "\xA9\"}\n".b }

      before { mock(usage).parse("\uFFFD\"}") { nil } }

      it('parses the scrubbed line') { scan }
    end

    context 'with the default files' do
      let(:sut) { described_class.new(usage:, extractor:) }

      before do
        mock(File).stat(file_path) { stat }
        mock(File).open(file_path, 'rb') { |&block| block.call(handle) }
      end

      it('reads the file with File') { scan }
    end

    context 'with the default usage' do
      let(:sut) { described_class.new(files:, extractor:) }

      before { mock(Dude::Transcript::TranscriptUsage).new { usage } }

      it('parses with the transcript usage') { scan }
    end

    context 'with the default extractor' do
      let(:sut) { described_class.new(files:, usage:) }

      before { mock(Dude::Transcript::SessionIdExtractor).new { extractor } }

      it('names the session with the extractor') { scan }
    end

    context 'when the file does not exist' do
      let(:missing_path) { '/nonexistent/file.jsonl' }
      let(:paths) { [missing_path, file_path] }

      before { stub(files).stat(missing_path) { raise Errno::ENOENT } }

      before { mock(cache).set_file_state(file_path, mtime, file_size) }

      it('continues with the next file') { scan }
    end

    context 'when the file does not exist, not opened' do
      let(:missing_path) { '/nonexistent/file.jsonl' }
      let(:paths) { [missing_path] }

      before do
        stub(files).stat(missing_path) { raise Errno::ENOENT }
        dont_allow(files).open(missing_path, 'rb')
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
        stub(files).stat(other_path) { stat_2 }
        stub(files).open(other_path, 'rb') { |&block| block.call(handle_2) }
        stub(handle_2).read { "#{line_1}\n" }
        stub(extractor).call(other_path) { 'sess-456' }
        stub(cache).file_state(other_path) { nil }
        mock(cache).set_file_state(other_path, 1001.0, line_1.bytesize + 1)
      end

      it('stores the state of the second file') { scan }
    end

    context 'when the cached offset is inside a character' do
      let(:cached) { [900.0, 5] }
      let(:content) { "\xA9\"}\n".b + line_2 + "\n" }

      before { mock(cache).add('5h', last_record) }

      it('adds the complete line after the broken one') { scan }
    end

    context 'when the cached offset is inside a character, stored state' do
      let(:cached) { [900.0, 5] }
      let(:content) { "\xA9\"}\n".b + line_2 + "\n" }

      before {
        mock(cache).set_file_state(file_path, mtime, 5 + content.bytesize)
      }

      it('stores the offset after the last line') { scan }
    end

    context 'with incomplete line at end of file' do
      let(:file_content) { "#{line_1}\n#{line_2}" }

      before { dont_allow(cache).add('5h', last_record) }

      it('does not add the incomplete line') { scan }
    end

    context 'with incomplete line at end of file, complete line' do
      let(:file_content) { "#{line_1}\n#{line_2}" }

      before { mock(cache).add('5h', first_record) }

      it('adds the complete line') { scan }
    end

    context 'with incomplete line at end of file, stored state' do
      let(:file_content) { "#{line_1}\n#{line_2}" }

      before {
        mock(cache).set_file_state(file_path, mtime, line_1.bytesize + 1)
      }

      it('stores the offset at the last newline') { scan }
    end

    context 'with no newline at all' do
      let(:file_content) { line_1 }

      before { dont_allow(cache).set_file_state }

      it('stores no state') { scan }
    end
  end
end
