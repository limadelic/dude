require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/clean'
require 'open3'

describe Dude::Local::Clean do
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
  let(:first_stamp) { 'Nov 18 7:33 PM ' }
  let(:second_stamp) { 'Nov 19 5:20 AM ' }
  let(:first_row) { "#{first_stamp}ship the parser on Monday" }
  let(:second_row) { "#{second_stamp}prepare the demo" }
  let(:entries) { [[first_id, first_row], [second_id, second_row]] }
  let(:first_text) { 'ship the parser' }
  let(:second_text) { 'prepare the demo now' }
  let(:first_line) { "#{first_stamp}#{first_text}" }
  let(:second_line) { "#{second_stamp}#{second_text}" }
  let(:first_entry) { { 'text' => first_text, 'ruling' => false } }
  let(:second_entry) { { 'text' => second_text, 'ruling' => false } }
  let(:cache) { {} }
  let(:cache_text) { JSON.generate(cache) }
  let(:written) { [] }
  let(:local_written) { [] }
  let(:reply) { "1\t-\t#{first_text}\n2\t-\t#{second_text}" }
  let(:run) { [reply, exit_status(true)] }
  let(:sent_lines) { ["1\tship the parser on Monday", "2\tprepare the demo"] }
  let(:input) do
    [Dude::Local::Prompt::PROMPT, 'Local:', local_text, 'Asks:', *sent_lines]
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
    it 'returns the cleaned rows in order with their timestamps' do
      expect(sut.call(entries)).to eq([first_line, second_line])
    end

    it 'runs the minion with the prompt, local and index lines on stdin' do
      mock(Open3).capture2(*command, stdin_data: input, chdir: home) do
        run
      end
      sut.call(entries)
    end

    it 'writes the new cleaned texts without timestamps to the cache file' do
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
        expect(sut.call(entries)).to eq([first_line, second_line])
      end
    end

    context 'when the cache file is not JSON' do
      let(:cache_text) { 'not json {{' }

      it 'returns the cleaned rows' do
        expect(sut.call(entries)).to eq([first_line, second_line])
      end
    end

    context 'when every ask is cached' do
      let(:cache) { { first_id => first_entry, second_id => second_entry } }

      before do
        dont_allow(Open3).capture2
      end

      it 'returns the cached rows with timestamps without calling claude' do
        expect(sut.call(entries)).to eq([first_line, second_line])
      end
    end

    context 'when one ask is cached' do
      let(:cached) { { 'text' => 'cached first', 'ruling' => false } }
      let(:cache) { { first_id => cached } }
      let(:sent_lines) { ["1\tprepare the demo"] }
      let(:reply) { "1\t-\t#{second_text}" }

      it 'sends only the new ask to the minion' do
        mock(Open3).capture2(*command, stdin_data: input, chdir: home) do
          run
        end
        sut.call(entries)
      end

      it 'returns the cached text first and the cleaned text second' do
        cached_line = "#{first_stamp}cached first"
        expect(sut.call(entries)).to eq([cached_line, second_line])
      end
    end

    context 'when the reply marks an ask as a ruling' do
      let(:reply) { "1\tR\t#{first_text}\n2\t-\t#{second_text}" }

      it 'returns the cleaned ruling without a prefix' do
        expect(sut.call(entries)).to eq([first_line, second_line])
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
        let(:sent_lines) { ["1\tprepare the demo"] }
        let(:reply) { "1\t-\t#{second_text}" }

        it 'returns the cached ruling without a prefix' do
          expect(sut.call(entries)).to eq([first_line, second_line])
        end
      end
    end

    context 'when the reply has a LOCAL part' do
      let(:ruling) { '- parser: ship the parser' }
      let(:reply) do
        "1\tR\t#{first_text}\n2\t-\t#{second_text}\n" \
          "=== LOCAL ===\nCUT Riley: ship the parser\n" \
          "ADD parser: ship the parser\n"
      end

      it 'returns the cleaned rows without the LOCAL part' do
        expect(sut.call(entries)).to eq([first_line, second_line])
      end

      it 'writes the local with the minion cuts and adds applied' do
        sut.call(entries)
        expect(local_written).to eq(
          ["Riley: ship the parser\n#{ruling}\n"]
        )
      end

      context 'when the ADD names a key of a later ask' do
        let(:reply) do
          "1\t-\t#{first_text}\n2\tR\t#{second_text}\n" \
            "=== LOCAL ===\nADD demo: prepare the demo now\n"
        end

        it 'writes the keyed line of the minion' do
          sut.call(entries)
          ruling = '- demo: prepare the demo now'
          expect(local_written).to eq(
            ["Riley: ship the parser\n#{ruling}\n"]
          )
        end
      end

      context 'when the ADD has no key' do
        let(:reply) do
          "1\t-\t#{first_text}\n2\t-\t#{second_text}\n=== LOCAL ===\nADD 9\n"
        end

        it 'writes nothing to the local' do
          sut.call(entries)
          expect(local_written).to be_empty
        end
      end

      context 'when the LOCAL part is blank' do
        let(:reply) do
          "1\t-\t#{first_text}\n2\t-\t#{second_text}\n=== LOCAL ===\n \n"
        end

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

    context 'when an ask is tagged R and the minion adds its key' do
      let(:reply) do
        "1\tR\t#{first_text}\n2\t-\t#{second_text}\n" \
          "=== LOCAL ===\nADD ship: ship the parser\n"
      end

      it 'appends the keyed line to the local' do
        sut.call(entries)
        ruling = '- ship: ship the parser'
        expect(local_written).to eq(["Riley: ship the parser\n#{ruling}\n"])
      end
    end

    context 'when an ask is tagged not R' do
      let(:second_row) { "#{second_stamp}continue" }
      let(:reply) do
        "1\t-\t#{first_text}\n2\t-\tcontinue\n=== LOCAL ===\n"
      end

      it 'does not write the ask to the local' do
        sut.call(entries)
        expect(local_written).to be_empty
      end
    end

    context 'when an ask has no tag or an unknown tag' do
      let(:reply) do
        "1\t#{first_text}\n2\tX\t#{second_text}\n=== LOCAL ===\n" \
          "ADD first: ship the parser\nADD second: prepare the demo now\n"
      end

      it 'appends both keyed lines of the minion to the local' do
        sut.call(entries)
        first_ruling = '- first: ship the parser'
        second_ruling = '- second: prepare the demo now'
        expect(local_written).to eq(
          ["Riley: ship the parser\n#{first_ruling}\n#{second_ruling}\n"]
        )
      end

      it 'returns the cleaned text of both asks' do
        expect(sut.call(entries)).to eq([first_line, second_line])
      end
    end

    context 'when the minion fails' do
      let(:run) { [reply, exit_status(false)] }

      it 'returns nothing' do
        expect(sut.call(entries)).to be_nil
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

      it 'returns nothing' do
        expect(sut.call(entries)).to be_nil
      end
    end

    context 'when the minion takes too long' do
      before do
        stub(Timeout).timeout(described_class::TIMEOUT) { raise Timeout::Error }
      end

      it 'returns nothing' do
        expect(sut.call(entries)).to be_nil
      end

      it 'writes nothing' do
        sut.call(entries)
        expect(written).to be_empty
      end
    end

    context 'when the reply holds an index that was not sent' do
      let(:reply) { "9\t-\tblorp\n1\t-\t#{first_text}" }
      let(:failed) { described_class::FAILED }

      it 'ignores that line' do
        expect(sut.call(entries)).to eq([first_line, failed])
      end
    end

    context 'when the reply has no line for an ask' do
      let(:reply) { "1\t-\t#{first_text}" }
      let(:failed) { described_class::FAILED }

      it 'returns the row of the other ask and one failure line' do
        expect(sut.call(entries)).to eq([first_line, failed])
      end

      it 'does not store that ask' do
        sut.call(entries)
        expect(written.last).not_to have_key(second_id)
      end
    end

    context 'when the reply skips two of three asks' do
      let(:third_id) { 'id-third' }
      let(:third_row) { "Nov 20 6:10 AM ship it" }
      let(:entries) do
        [[first_id, first_row], [second_id, second_row], [third_id, third_row]]
      end
      let(:reply) { "1\t-\t#{first_text}" }

      it 'prints the failure line exactly once' do
        expect(sut.call(entries).count(described_class::FAILED)).to eq(1)
      end
    end

    context 'when the reply skips an ask that holds a swear word' do
      let(:second_row) { "#{second_stamp}this fucking parser" }
      let(:reply) { "1\t-\t#{first_text}" }

      it 'prints no raw text of that ask' do
        expect(sut.call(entries).join).not_to include('fucking')
      end
    end

    context 'when the minion drops an ask with no content' do
      let(:reply) { "1\t-\t\n2\t-\t#{second_text}" }

      it 'returns no row for that ask' do
        expect(sut.call(entries)).to eq([second_line])
      end

      it 'caches that ask with empty text' do
        sut.call(entries)
        expect(written.last).to include(
          first_id => { 'text' => '', 'ruling' => false }
        )
      end

      context 'when the dropped ask is read from the cache' do
        let(:cache) { { first_id => { 'text' => '', 'ruling' => false } } }
        let(:sent_lines) { ["1\tprepare the demo"] }
        let(:reply) { "1\t-\t#{second_text}" }

        it 'returns no row for that ask' do
          expect(sut.call(entries)).to eq([second_line])
        end
      end
    end

    context 'when the cache holds an ask with its timestamp from an old run' do
      let(:cache) do
        { first_id => { 'text' => first_line, 'ruling' => false } }
      end
      let(:sent_lines) { ["1\tprepare the demo"] }
      let(:reply) { "1\t-\t#{second_text}" }

      it 'returns the timestamp once' do
        expect(sut.call(entries)).to eq([first_line, second_line])
      end
    end

    context 'when the ask has no uuid' do
      let(:entries) { [[nil, first_row]] }
      let(:sent_lines) { ["1\tship the parser on Monday"] }
      let(:reply) { "1\t-\t#{first_text}" }

      it 'returns the cleaned row' do
        expect(sut.call(entries)).to eq([first_line])
      end

      it 'stores nothing' do
        sut.call(entries)
        expect(written).to be_empty
      end
    end

    context 'when a ruling is swearing and the minion cleans it' do
      let(:first_row) { "#{first_stamp}this fucking parser" }
      let(:reply) do
        "1\tR\t#{first_text}\n2\t-\t#{second_text}\n" \
          "=== LOCAL ===\nADD parser: ship the parser\n"
      end

      it 'writes the cleaned words and no swearing to the local' do
        sut.call(entries)
        ruling = "Riley: ship the parser\n- parser: ship the parser\n"
        expect(local_written).to eq([ruling])
        expect(local_written.join).not_to include('fucking')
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
