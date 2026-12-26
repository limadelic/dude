require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/status_line/brain/tokens/log'
require 'tmpdir'

describe Dude::StatusLine::Brain::Tokens::Log do
  let(:path) { File.join(Dir.mktmpdir('log'), 'session.jsonl') }
  let(:sut) { described_class.new(path) }

  def usage(tokens, side: false)
    line = { isSidechain: side, message: { usage: { input_tokens: tokens } } }
    "#{JSON.generate(line)}\n"
  end

  def compact = "#{JSON.generate(
    type: 'system',
    subtype: 'compact_boundary'
  )}\n"

  def write_log(*lines) = File.write(path, lines.join)

  def append_log(*lines) = File.write(path, lines.join, mode: 'a')

  def tokens_of(state = {}) = sut.advance(state)['tokens']

  context 'without a log' do
    it 'keeps the state' do
      state = { 'offset' => 5 }
      expect(described_class.new(nil).advance(state)).to eq(state)
    end
  end

  context 'with requests in the log' do
    before { write_log(usage(100), usage(200)) }

    it 'takes the tokens of the first request' do
      expect(tokens_of).to eq(100)
    end

    it 'reads up to the end of the log' do
      expect(sut.advance({})['offset']).to eq(File.size(path))
    end

    it 'sums input, cache read and cache creation tokens' do
      line = {
        message: {
          usage: {
            input_tokens: 5, cache_read_input_tokens: 60,
            cache_creation_input_tokens: 2
          }
        }
      }
      write_log("#{JSON.generate(line)}\n")

      expect(tokens_of).to eq(67)
    end
  end

  context 'with a sidechain request first' do
    before { write_log(usage(900, side: true), usage(200)) }

    it 'takes the first request of the main chain' do
      expect(tokens_of).to eq(200)
    end
  end

  context 'with a compact in the log' do
    before { write_log(usage(100), compact, usage(20), usage(30)) }

    it 'takes the first request after the last compact' do
      expect(tokens_of).to eq(20)
    end
  end

  context 'with a compact and no request after it' do
    before { write_log(usage(100), compact) }

    it 'has no tokens' do
      expect(tokens_of).to be_nil
    end
  end

  context 'with a compact far back in a big log' do
    before do
      filler = "#{JSON.generate(type: 'user')}\n" * 100_000
      write_log(compact, filler, usage(77))
    end

    it 'finds the compact across the chunks and takes its first request' do
      expect(tokens_of).to eq(77)
    end
  end

  context 'with an incomplete last line' do
    before { write_log(usage(100), usage(200).chomp) }

    it 'reads only the complete lines' do
      partial = usage(200).chomp.bytesize
      expect(sut.advance({})['offset']).to eq(File.size(path) - partial)
    end

    it 'reads the line when it is complete' do
      state = sut.advance({})
      append_log("\n")
      expect(sut.advance(state)['tokens']).to eq(100)
    end
  end

  context 'with a second tick' do
    before { write_log(compact, usage(40)) }

    it 'reads only the bytes after the offset' do
      state = sut.advance({})
      append_log(usage(999))
      expect(sut.advance(state)).to eq(
        'path' => path, 'offset' => File.size(path), 'tokens' => 40, 'mark' => 0
      )
    end

    it 'keeps the saved tokens when a line before the offset changes' do
      state = sut.advance({})
      write_log(compact, usage(20))

      expect(sut.advance(state)['tokens']).to eq(40)
    end

    it 'takes a new compact from the new bytes' do
      state = sut.advance({})
      append_log(compact, usage(15))
      expect(sut.advance(state)['tokens']).to eq(15)
    end
  end

  context 'with a log that became shorter' do
    before { write_log(usage(50)) }

    it 'scans the log again' do
      expect(sut.advance('offset' => 9_999, 'tokens' => 7)['tokens']).to eq(50)
    end
  end

  context 'with no request in the log' do
    before { write_log("{\"type\":\"user\"}\n") }

    it 'has no tokens' do
      expect(tokens_of).to be_nil
    end
  end

  context 'with a zero token line' do
    before { write_log(usage(0), usage(200)) }

    it 'skips the line with no tokens' do
      expect(tokens_of).to eq(200)
    end
  end

  context 'with a state of another file' do
    before { write_log(usage(100)) }

    it 'scans the log again' do
      state = { 'path' => '/other.jsonl', 'offset' => 0, 'tokens' => 999 }
      expect(sut.advance(state)['tokens']).to eq(100)
    end
  end

  context 'with a broken token count in the state' do
    before { write_log(usage(100)) }

    it 'scans the log again' do
      state = { 'path' => path, 'offset' => 0, 'tokens' => 'abc' }
      expect(sut.advance(state)['tokens']).to eq(100)
    end
  end
end
