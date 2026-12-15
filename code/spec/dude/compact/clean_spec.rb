require_relative '../../spec_helper'
require_relative '../../../lib/dude/compact/clean'
require 'open3'

describe Dude::Compact::Clean do
  include RR::DSL

  let(:sut) { described_class.new(path, local, minion) }
  let(:path) { '/zorb/session.clean.json' }
  let(:local) { '/zorb/CLAUDE.local.md' }
  let(:minion) { Object.new }
  let(:command) { ['env', 'claude', '-p', '--model', 'haiku', '--tools', ''] }
  let(:home) { '/zorb/home' }
  let(:local_text) { 'Riley: ship the parser' }
  let(:first_id) { 'id-first' }
  let(:second_id) { 'id-second' }
  let(:first_row) { 'Nov 18 7:33 PM ship the parser on Monday' }
  let(:second_row) { 'Nov 19 5:20 AM prepare the demo' }
  let(:entries) { [[first_id, first_row], [second_id, second_row]] }
  let(:first_text) { 'Nov 18 7:33 PM ship the parser' }
  let(:second_text) { 'Nov 19 5:20 AM prepare the demo now' }
  let(:first_entry) { { 'text' => first_text, 'ruling' => false } }
  let(:second_entry) { { 'text' => second_text, 'ruling' => false } }
  let(:cache) { {} }
  let(:cache_text) { JSON.generate(cache) }
  let(:written) { [] }
  let(:local_written) { [] }
  let(:reply) do
    "#{first_id}\t-\t#{first_text}\n#{second_id}\t-\t#{second_text}"
  end
  let(:run) { [reply, exit_status(true)] }
  let(:sent_lines) do
    ["#{first_id}\t#{first_row}", "#{second_id}\t#{second_row}"]
  end
  let(:input) do
    [described_class::PROMPT, 'Local:', local_text, 'Asks:', *sent_lines]
      .join("\n")
  end

  before do
    stub(minion).command { command }
    stub(minion).home { home }
    stub(Open3).capture2 { run }
    stub(File).read(path) { cache_text }
    stub(File).read(local) { local_text }
    stub(File).write(path, anything) { |_, data| written << JSON.parse(data) }
    stub(File).write(local, anything) { |_, text| local_written << text }
  end

  def exit_status(success)
    status = Object.new
    stub(status).success? { success }
    status
  end

  describe '.cache' do
    it 'names the cache file next to the transcript' do
      cache = described_class.cache('/zorb/session.jsonl')
      expect(cache).to eq('/zorb/session.clean.json')
    end
  end

  describe '#call' do
    it 'returns the cleaned rows in order' do
      expect(sut.call(entries)).to eq([first_text, second_text])
    end

    it 'runs the minion with the prompt, local and uuid lines on stdin' do
      mock(Open3).capture2(*command, stdin_data: input, chdir: home) do
        run
      end
      sut.call(entries)
    end

    it 'writes the new cleaned texts to the cache file' do
      sut.call(entries)
      expected = { first_id => first_entry, second_id => second_entry }
      expect(written.last).to eq(expected)
    end

    context 'when the cache file already holds an old ask' do
      let(:cache) { { 'id-old' => 'old text' } }

      it 'keeps the old ask in the cache file' do
        sut.call(entries)
        expected = { 'text' => 'old text', 'ruling' => false }
        expect(written.last).to include('id-old' => expected)
      end

      it 'adds the new asks to the cache file' do
        sut.call(entries)
        expect(written.last).to include(first_id => first_entry)
      end
    end

    context 'when the cache file is missing' do
      let(:cache_text) { raise Errno::ENOENT }

      it 'returns the cleaned rows' do
        expect(sut.call(entries)).to eq([first_text, second_text])
      end
    end

    context 'when the cache file is not JSON' do
      let(:cache_text) { 'not json {{' }

      it 'returns the cleaned rows' do
        expect(sut.call(entries)).to eq([first_text, second_text])
      end
    end

    context 'when every ask is cached' do
      let(:cache) { { first_id => first_entry, second_id => second_entry } }

      before do
        dont_allow(Open3).capture2
      end

      it 'returns the cached texts without calling claude' do
        expect(sut.call(entries)).to eq([first_text, second_text])
      end
    end

    context 'when one ask is cached' do
      let(:cached) { { 'text' => 'cached first', 'ruling' => false } }
      let(:cache) { { first_id => cached } }
      let(:sent_lines) { ["#{second_id}\t#{second_row}"] }
      let(:reply) { "#{second_id}\t-\t#{second_text}" }

      it 'sends only the new ask to the minion' do
        mock(Open3).capture2(*command, stdin_data: input, chdir: home) do
          run
        end
        sut.call(entries)
      end

      it 'returns the cached text first and the cleaned text second' do
        expect(sut.call(entries)).to eq(['cached first', second_text])
      end
    end

    context 'when the reply marks an ask as a ruling' do
      let(:reply) do
        "#{first_id}\tR\t#{first_text}\n#{second_id}\t-\t#{second_text}"
      end

      it 'prefixes the ruling line' do
        expect(sut.call(entries)).to eq(["RULING #{first_text}", second_text])
      end

      it 'caches the ask as a ruling' do
        sut.call(entries)
        expect(written.last).to include(
          first_id => { 'text' => first_text, 'ruling' => true }
        )
      end

      context 'when the ruling is cached' do
        let(:cached) { { 'text' => first_text, 'ruling' => true } }
        let(:cache) { { first_id => cached } }
        let(:sent_lines) { ["#{second_id}\t#{second_row}"] }
        let(:reply) { "#{second_id}\t-\t#{second_text}" }

        it 'prefixes the cached ruling' do
          expect(sut.call(entries)).to eq(["RULING #{first_text}", second_text])
        end
      end
    end

    context 'when the reply has a LOCAL part' do
      let(:full_local) do
        "Riley: ship the parser\n## Rulings\n" \
          "- the human, Nov 18: \"ship the parser\"\n"
      end
      let(:reply) do
        "#{first_id}\tR\t#{first_text}\n#{second_id}\t-\t#{second_text}\n" \
          "=== LOCAL ===\n#{full_local}"
      end

      it 'returns the cleaned rows without the LOCAL part' do
        expect(sut.call(entries)).to eq(["RULING #{first_text}", second_text])
      end

      it 'writes the full local the minion returned' do
        sut.call(entries)
        expect(local_written).to eq([full_local])
      end

      context 'when the LOCAL part is blank' do
        let(:reply) { "#{first_id}\t-\t#{first_text}\n=== LOCAL ===\n \n" }

        it 'writes nothing' do
          sut.call(entries)
          expect(local_written).to be_empty
        end
      end

      context 'when there is no local path' do
        let(:local) { nil }

        it 'writes nothing' do
          sut.call(entries)
          expect(local_written).to be_empty
        end
      end
    end

    context 'when the reply has no LOCAL part' do
      it 'writes nothing to the local' do
        sut.call(entries)
        expect(local_written).to be_empty
      end
    end

    context 'when the minion fails' do
      let(:run) { [reply, exit_status(false)] }

      it 'returns the raw rows' do
        expect(sut.call(entries)).to eq([first_row, second_row])
      end

      it 'writes nothing' do
        sut.call(entries)
        expect(written).to be_empty
      end

      it 'writes nothing to the local' do
        sut.call(entries)
        expect(local_written).to be_empty
      end
    end

    context 'when the minion prints nothing' do
      let(:run) { ['', exit_status(true)] }

      it 'returns the raw rows' do
        expect(sut.call(entries)).to eq([first_row, second_row])
      end
    end

    context 'when the minion takes too long' do
      before do
        stub(Timeout).timeout(described_class::TIMEOUT) { raise Timeout::Error }
      end

      it 'returns the raw rows' do
        expect(sut.call(entries)).to eq([first_row, second_row])
      end

      it 'writes nothing' do
        sut.call(entries)
        expect(written).to be_empty
      end
    end

    context 'when the reply holds a uuid that was not sent' do
      let(:reply) { "id-stranger\t-\tblorp\n#{first_id}\t-\t#{first_text}" }

      it 'ignores that line' do
        expect(sut.call(entries)).to eq([first_text, second_row])
      end
    end

    context 'when the reply has no line for an ask' do
      let(:reply) { "#{first_id}\t-\t#{first_text}" }

      it 'returns the raw row for that ask' do
        expect(sut.call(entries)).to eq([first_text, second_row])
      end

      it 'does not store that ask' do
        sut.call(entries)
        expect(written.last).not_to have_key(second_id)
      end
    end

    context 'when the minion drops an ask with no content' do
      let(:reply) { "#{first_id}\t-\t\n#{second_id}\t-\t#{second_text}" }

      it 'returns no row for that ask' do
        expect(sut.call(entries)).to eq([second_text])
      end

      it 'caches that ask with empty text' do
        sut.call(entries)
        expect(written.last).to include(
          first_id => { 'text' => '', 'ruling' => false }
        )
      end

      context 'when the dropped ask is read from the cache' do
        let(:cache) { { first_id => { 'text' => '', 'ruling' => false } } }
        let(:sent_lines) { ["#{second_id}\t#{second_row}"] }
        let(:reply) { "#{second_id}\t-\t#{second_text}" }

        it 'returns no row for that ask' do
          expect(sut.call(entries)).to eq([second_text])
        end
      end
    end

    context 'when the ask has no uuid' do
      let(:entries) { [[nil, first_row]] }
      let(:sent_lines) { ["\t#{first_row}"] }
      let(:reply) { "\t-\t#{first_text}" }

      it 'returns the cleaned row' do
        expect(sut.call(entries)).to eq([first_text])
      end

      it 'stores nothing' do
        sut.call(entries)
        expect(written).to be_empty
      end
    end

    context 'when there are no asks' do
      let(:entries) { [] }

      before do
        dont_allow(Open3).capture2
      end

      it 'returns no rows without calling the minion' do
        expect(sut.call(entries)).to eq([])
      end
    end
  end
end
