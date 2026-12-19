require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/words'

describe Dude::Local::Words do
  include RR::DSL

  let(:sut) { described_class.new(path) }
  let(:path) { '/fake/session.jsonl' }
  let(:exists) { true }
  let(:rows) { [typed(words)] }
  let(:lines) { rows.map { |row| JSON.generate(row) } }
  let(:words) { 'ship the parser on Monday' }
  let(:stamp) { '2026-12-01T10:00:00.000Z' }
  let(:later) { '2026-12-01T10:00:30.000Z' }
  let(:much_later) { '2026-12-02T10:00:00.000Z' }
  let(:entry) { { time: stamp, text: words, source: 'typed' } }
  let(:human) { { 'kind' => 'human' } }
  let(:peer) { { 'kind' => 'peer' } }
  let(:coordinator) { { 'kind' => 'coordinator' } }
  let(:sdk) { { 'origin' => nil, 'entrypoint' => 'sdk-cli' } }
  let(:reminder) { "<system-reminder>\nnoise\n</system-reminder>" }
  let(:hook) { '<user-prompt-submit-hook>go</user-prompt-submit-hook>' }
  let(:bash) { '<bash-input>ls</bash-input>' }
  let(:local_output) { '<local-command-stdout>out</local-command-stdout>' }
  let(:compact) { '<command-name>/compact</command-name>' }
  let(:slash) do
    "<command-message>loop</command-message>\n" \
      "<command-name>/loop</command-name>\n" \
      "<command-args>30 mins check the build</command-args>"
  end
  let(:slash_text) { '/loop 30 mins check the build' }
  let(:second) { { time: later, text: 'second', source: 'typed' } }

  before do
    stub(File).file?(path) { exists }
    stub(File).foreach(path) { lines }
  end

  def typed(content, at = stamp, extra = {})
    {
      'type' => 'user', 'timestamp' => at, 'origin' => human,
      'promptSource' => 'typed',
      'message' => { 'role' => 'user', 'content' => content }
    }.merge(extra)
  end

  def queued(prompt, at: stamp, origin: 'human', type: 'queued_command')
    {
      'type' => 'attachment', 'timestamp' => at,
      'attachment' => {
        'type' => type, 'prompt' => prompt,
        'origin' => origin && { 'kind' => origin }
      }
    }
  end

  describe '#call' do
    it 'returns the words the human typed' do
      expect(sut.call).to eq([entry])
    end

    context 'when the content is a list of parts' do
      let(:rows) { [typed([{ 'type' => 'text', 'text' => words }])] }

      it 'returns the text part' do
        expect(sut.call).to eq([entry])
      end
    end

    context 'when the list has a tool result and an image' do
      let(:parts) do
        [
          { 'type' => 'tool_result', 'content' => 'out' },
          { 'type' => 'image' },
          { 'type' => 'text', 'text' => words }
        ]
      end
      let(:rows) { [typed(parts)] }

      it 'gives no text for them' do
        expect(sut.call).to eq([entry])
      end
    end

    context 'when the human queued the row' do
      let(:rows) { [typed(words, stamp, 'promptSource' => 'queued')] }

      it 'counts it' do
        expect(sut.call).to eq([entry])
      end
    end

    context 'when the human typed a meta row' do
      let(:rows) { [typed(words, stamp, 'isMeta' => true)] }

      it 'stays out' do
        expect(sut.call).to eq([])
      end
    end

    context 'when the prompt is a suggestion accepted' do
      let(:rows) do
        [typed(words, stamp, 'promptSource' => 'suggestion_accepted')]
      end

      it 'stays out' do
        expect(sut.call).to eq([])
      end
    end

    context 'when a peer message is a user row' do
      let(:rows) { [typed(words, stamp, 'origin' => peer, 'isMeta' => true)] }

      it 'stays out' do
        expect(sut.call).to eq([])
      end
    end

    context 'when a task notification is a user row' do
      let(:rows) do
        [typed(words, stamp, 'origin' => { 'kind' => 'task-notification' })]
      end

      it 'stays out' do
        expect(sut.call).to eq([])
      end
    end

    context 'when a hook text has no origin' do
      let(:rows) { [typed(hook, stamp, 'origin' => nil)] }

      it 'stays out' do
        expect(sut.call).to eq([])
      end
    end

    context 'when a compact summary has no origin' do
      let(:rows) do
        [typed(words, stamp, 'origin' => nil, 'isCompactSummary' => true)]
      end

      it 'stays out' do
        expect(sut.call).to eq([])
      end
    end

    context 'when a skill text is meta with no origin' do
      let(:rows) { [typed(words, stamp, 'origin' => nil, 'isMeta' => true)] }

      it 'stays out' do
        expect(sut.call).to eq([])
      end
    end

    context 'when the brief of a program is a meta coordinator row' do
      let(:rows) do
        [typed(words, stamp, 'origin' => coordinator, 'isMeta' => true)]
      end

      it 'stays out' do
        expect(sut.call).to eq([])
      end
    end

    context 'when claude -p runs with the sdk prompt source' do
      let(:rows) { [typed(words, stamp, sdk.merge('promptSource' => 'sdk'))] }

      it 'stays out' do
        expect(sut.call).to eq([])
      end
    end

    context 'when claude -p runs with no prompt source' do
      let(:rows) { [typed(words, stamp, sdk.merge('promptSource' => nil))] }

      it 'stays out' do
        expect(sut.call).to eq([])
      end
    end

    context 'when a bash input has no origin' do
      let(:rows) { [typed(bash, stamp, 'origin' => nil)] }

      it 'stays out' do
        expect(sut.call).to eq([])
      end
    end

    context 'when a local command output has no origin' do
      let(:rows) { [typed(local_output, stamp, 'origin' => nil)] }

      it 'stays out' do
        expect(sut.call).to eq([])
      end
    end

    context 'when a slash command has words after it' do
      let(:rows) { [typed(slash)] }

      it 'returns the command as typed' do
        expect(sut.call).to eq([entry.merge(text: slash_text)])
      end
    end

    context 'when a slash command has no words after it' do
      let(:rows) { [typed(compact)] }

      it 'stays out' do
        expect(sut.call).to eq([])
      end
    end

    context 'when a system reminder comes before the words' do
      let(:rows) { [typed("#{reminder}#{words}")] }

      it 'cuts the reminder and keeps the words' do
        expect(sut.call).to eq([entry])
      end
    end

    context 'when a system reminder is the whole text' do
      let(:rows) { [typed(reminder)] }

      it 'stays out' do
        expect(sut.call).to eq([])
      end
    end

    context 'when the same words are typed and queued' do
      let(:rows) { [typed(words), queued(words, at: later)] }

      it 'counts the first one only' do
        expect(sut.call).to eq([entry])
      end
    end

    context 'when the same words are queued first and typed after' do
      let(:rows) { [queued(words), typed(words, later)] }

      it 'counts the first one only' do
        expect(sut.call).to eq([entry.merge(source: 'queued')])
      end
    end

    context 'when the same words are typed again much later' do
      let(:rows) { [typed(words), typed(words, much_later)] }

      it 'counts both' do
        expect(sut.call).to eq([entry, entry.merge(time: much_later)])
      end
    end

    context 'when a queued attachment comes from a peer' do
      let(:rows) { [queued(words, origin: 'peer')] }

      it 'stays out' do
        expect(sut.call).to eq([])
      end
    end

    context 'when a queued attachment comes from a task notification' do
      let(:rows) { [queued(words, origin: 'task-notification')] }

      it 'stays out' do
        expect(sut.call).to eq([])
      end
    end

    context 'when a queued attachment comes from a coordinator' do
      let(:rows) { [queued(words, origin: 'coordinator')] }

      it 'stays out' do
        expect(sut.call).to eq([])
      end
    end

    context 'when a queued attachment has no origin' do
      let(:rows) { [queued(words, origin: nil)] }

      it 'stays out' do
        expect(sut.call).to eq([])
      end
    end

    context 'when an attachment from the human is not a queued command' do
      let(:rows) { [queued(words, type: 'file')] }

      it 'stays out' do
        expect(sut.call).to eq([])
      end
    end

    context 'when the human queued a prompt' do
      let(:rows) { [queued(words)] }

      it 'returns it as queued' do
        expect(sut.call).to eq([entry.merge(source: 'queued')])
      end
    end

    context 'when the origin kind is unknown' do
      let(:rows) { [typed(words, stamp, 'origin' => { 'kind' => 'weird' })] }

      it 'stays out' do
        expect(sut.call).to eq([])
      end
    end

    context 'when the row type is unknown' do
      let(:rows) { [typed(words, stamp, 'type' => 'system')] }

      it 'stays out' do
        expect(sut.call).to eq([])
      end
    end

    context 'when the timestamp is missing' do
      let(:rows) { [typed(words, nil)] }

      it 'stays out' do
        expect(sut.call).to eq([])
      end
    end

    context 'when a line is broken' do
      let(:lines) { ['{"type":', JSON.generate(typed(words))] }

      it 'skips it' do
        expect(sut.call).to eq([entry])
      end
    end

    context 'when a line is not an object' do
      let(:lines) { ['[1]', JSON.generate(typed(words))] }

      it 'skips it' do
        expect(sut.call).to eq([entry])
      end
    end

    context 'when the file is missing' do
      let(:exists) { false }

      it 'returns an empty list' do
        expect(sut.call).to eq([])
      end
    end

    context 'when the rows are out of time order' do
      let(:rows) { [typed('second', later), typed(words, stamp)] }

      it 'returns the oldest first with its time' do
        expect(sut.call).to eq([entry, second])
      end
    end
  end
end
