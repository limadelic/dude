require 'json'
require 'tmpdir'
require 'fileutils'
require_relative '../spec_helper'
require_relative '../../lib/dude/status_line/context_base'

describe Dude::StatusLine::ContextBase do
  around do |example|
    Dir.mktmpdir do |dir|
      @dir = dir
      with_home { example.run }
    end
  end

  let(:sut) { described_class.new(session) }
  let(:session) { { 'transcript_path' => transcript } }
  let(:transcript) { write_transcript(*lines) }
  let(:lines) { [prompt] }
  let(:prompt) { user_line('hello') }
  let(:clear) { user_line('<command-name>/clear</command-name>') }
  let(:tool_result) do
    user_line([{ 'type' => 'tool_result', 'content' => clear_text }])
  end
  let(:clear_block) { user_line([{ 'type' => 'text', 'text' => clear_text }]) }
  let(:clear_text) { '<command-name>/clear</command-name>' }
  let(:big) { 150_000 }
  let(:half) { 83_500 }
  let(:cache_path) { File.join(Dir.home, '.claude/dude/context_base.json') }

  def with_home
    home = ENV['HOME']
    ENV['HOME'] = File.join(@dir, 'home')
    yield
  ensure
    ENV['HOME'] = home
  end

  def user_line(content)
    message = { 'role' => 'user', 'content' => content }
    { 'type' => 'user', 'message' => message }
  end

  def assistant(input, extra = {})
    usage = {
      'input_tokens' => input,
      'cache_read_input_tokens' => 0,
      'cache_creation_input_tokens' => 0
    }
    { 'type' => 'assistant', 'message' => { 'usage' => usage.merge(extra) } }
  end

  def write_transcript(*rows)
    path = File.join(@dir, 'session.jsonl')
    File.write(path, text(rows))
    path
  end

  def append(*rows)
    File.write(transcript, text(rows), mode: 'a')
  end

  def text(rows)
    rows.map { |row| "#{encode(row)}\n" }.join
  end

  def encode(row)
    row.is_a?(String) ? row : JSON.generate(row)
  end

  def write_cache(entry)
    FileUtils.mkdir_p(File.dirname(cache_path))
    File.write(cache_path, JSON.generate(transcript => entry))
  end

  def rewrite_in_place(line)
    filler = JSON.generate(type: 'system').ljust(line.bytesize)
    File.binwrite(transcript, File.binread(transcript).sub(line, filler))
  end

  describe '#percentage' do
    context 'without a transcript' do
      let(:session) { {} }

      it 'is 0' do
        expect(sut.percentage).to eq(0)
      end
    end

    context 'when the transcript file is missing' do
      let(:session) { { 'transcript_path' => File.join(@dir, 'none.jsonl') } }

      it 'is 0' do
        expect(sut.percentage).to eq(0)
      end
    end

    context 'with no assistant line' do
      it 'is 0' do
        expect(sut.percentage).to eq(0)
      end
    end

    context 'with assistant lines and no clear' do
      let(:lines) { [prompt, assistant(half), assistant(big)] }

      it 'takes the first assistant usage' do
        expect(sut.percentage).to eq(50)
      end
    end

    context 'with a clear after the first assistant line' do
      let(:lines) do
        [prompt, assistant(big), clear, prompt, assistant(half), assistant(big)]
      end

      it 'takes the first assistant usage after the clear' do
        expect(sut.percentage).to eq(50)
      end
    end

    context 'with a clear inside a tool result' do
      let(:lines) { [prompt, assistant(half), tool_result] }

      it 'keeps the base' do
        expect(sut.percentage).to eq(50)
      end
    end

    context 'with a clear as a text block' do
      let(:lines) do
        [prompt, assistant(big), clear_block, prompt, assistant(half)]
      end

      it 'takes the first assistant usage after the clear' do
        expect(sut.percentage).to eq(50)
      end
    end

    context 'with a clear and no assistant line after it' do
      let(:lines) { [prompt, assistant(half), clear] }

      it 'is 0' do
        expect(sut.percentage).to eq(0)
      end
    end

    context 'with usage only in the iterations' do
      let(:iterations) do
        [{ 'input_tokens' => 40_000 }, { 'input_tokens' => 43_500 }]
      end
      let(:lines) { [prompt, assistant(0, 'iterations' => iterations)] }

      it 'sums the iterations' do
        expect(sut.percentage).to eq(50)
      end
    end

    context 'with a zero usage before the real answer' do
      let(:lines) { [prompt, assistant(0), assistant(half)] }

      it 'takes the next real answer as the base' do
        expect(sut.percentage).to eq(50)
      end
    end

    context 'with a malformed line' do
      let(:lines) { ['{"type":', assistant(half)] }

      it 'skips the malformed line' do
        expect(sut.percentage).to eq(50)
      end
    end

    context 'when the last line has no newline yet' do
      let(:lines) { [prompt] }

      before do
        write_cache('offset' => File.size(transcript), 'base' => nil)
        File.write(transcript, encode(assistant(half)), mode: 'a')
        File.write(transcript, "\n", mode: 'a')
      end

      it 'reads the line once its newline is written' do
        expect(sut.percentage).to eq(50)
      end
    end

    context 'when the last assistant line has no newline yet' do
      let(:lines) { [prompt] }

      before { File.write(transcript, encode(assistant(half)), mode: 'a') }

      it 'is 0' do
        expect(sut.percentage).to eq(0)
      end
    end

    context 'when read again after lines are appended' do
      let(:lines) { [prompt, assistant(half)] }

      before { append(assistant(big)) }

      it 'keeps the first base when a later assistant line is appended' do
        expect(sut.percentage).to eq(50)
      end
    end

    context 'when only the lines after the stored offset are read' do
      let(:lines) { [prompt, assistant(half)] }

      before do
        write_cache('offset' => File.size(transcript), 'base' => half)
        rewrite_in_place(encode(assistant(half)))
      end

      it 'keeps the base of the rewritten line' do
        expect(sut.percentage).to eq(50)
      end
    end

    context 'when a clear is appended after the base was read' do
      let(:lines) { [prompt, assistant(big)] }

      before do
        write_cache('offset' => File.size(transcript), 'base' => big)
        append(clear, prompt, assistant(half))
      end

      it 'takes the next assistant usage as the base' do
        expect(sut.percentage).to eq(50)
      end
    end

    context 'when the transcript is shorter than the stored offset' do
      let(:lines) { [prompt, assistant(big)] }

      before do
        write_cache('offset' => File.size(transcript) + 100, 'base' => big)
        write_transcript(prompt, assistant(half))
      end

      it 'starts again from the top' do
        expect(sut.percentage).to eq(50)
      end
    end

    context 'when the cache entry has a text base' do
      let(:lines) { [prompt, assistant(half)] }

      before { write_cache('offset' => 0, 'base' => 'x') }

      it 'reads from the top' do
        expect(sut.percentage).to eq(50)
      end
    end

    context 'when the cache entry has a negative offset' do
      let(:lines) { [prompt, assistant(half)] }

      before { write_cache('offset' => -1) }

      it 'reads from the top' do
        expect(sut.percentage).to eq(50)
      end
    end

    context 'when the cache file is broken' do
      let(:lines) { [prompt, assistant(half)] }

      before do
        FileUtils.mkdir_p(File.dirname(cache_path))
        File.write(cache_path, '{"broken')
      end

      it 'starts from the top' do
        expect(sut.percentage).to eq(50)
      end
    end
  end
end
