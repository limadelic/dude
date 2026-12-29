require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/recap/words'

module Dude
  module Local
    module Recap
      describe Words do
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
        let(:later_entry) { entry.merge(time: later) }
        let(:last_entry) { entry.merge(time: much_later) }
        let(:queued_entry) { entry.merge(source: 'queued') }
        let(:queued_next) { queued_entry.merge(time: later) }
        let(:queued_last) { queued_entry.merge(time: much_later) }
        let(:queued_two) { queued_entry.merge(text: 'second', time: later) }
        let(:human) { { 'kind' => 'human' } }
        let(:peer) { { 'kind' => 'peer' } }
        let(:coordinator) { { 'kind' => 'coordinator' } }
        let(:sdk) { { 'origin' => nil, 'entrypoint' => 'sdk-cli' } }
        let(:reminder) { "<system-reminder>\nnoise\n</system-reminder>" }
        let(:hook) { '<user-prompt-submit-hook>go</user-prompt-submit-hook>' }
        let(:bash) { '<bash-input>ls</bash-input>' }
        let(:local_output) do
          '<local-command-stdout>out</local-command-stdout>'
        end
        let(:compact) { '<command-name>/compact</command-name>' }
        let(:slash) do
          "<command-message>loop</command-message>\n" \
      "<command-name>/loop</command-name>\n" \
      "<command-args>30 mins check the build</command-args>"
        end
        let(:turned_slash) do
          "<command-args>30 mins</command-args>\n" \
      "<command-name>/loop</command-name>"
        end
        let(:slash_text) { '/loop 30 mins check the build' }
        let(:mention) { 'please check <command-name>/loop</command-name> now' }
        let(:second) do
          { time: later, text: 'second', source: 'typed' }
        end
        let(:scrubbed) { "ship \uFFFD the parser on Monday" }
        let(:at_window) { '2026-12-01T10:01:00.000Z' }
        let(:past_window) { '2026-12-01T10:01:01.000Z' }
        let(:padded_slash) do
          "<command-name>/loop</command-name>\n" \
      "<command-args>  30 mins  </command-args>"
        end
        let(:nameless) { '<command-args>30 mins</command-args>' }
        let(:text_parts) do
          [
            { 'type' => 'text', 'text' => 'alpha' },
            { 'type' => 'text', 'text' => nil },
            { 'type' => 'text', 'text' => 7 },
            { 'type' => 'text', 'text' => 'beta' }
          ]
        end

        before do
          stub(Files).file?(path) { exists }
          stub(Files).foreach(path) { lines }
        end

        def typed(content, at = stamp, extra = {})
          {
            'type' => 'user', 'timestamp' => at, 'origin' => human,
            'promptSource' => 'typed', 'uuid' => 'typed-uuid',
            'message' => { 'role' => 'user', 'content' => content }
          }.merge(extra)
        end

        def attachment(value)
          {
            'type' => 'attachment', 'timestamp' => stamp,
            'attachment' => value
          }
        end

        def queued(prompt, at: stamp, origin: 'human', uuid: 'queued-uuid',
          type: 'queued_command')
          {
            'type' => 'attachment', 'timestamp' => at, 'uuid' => uuid,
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

          context 'when the text parts have nil and number texts' do
            let(:rows) { [typed(text_parts)] }

            it 'skips them and joins the rest with no empty line' do
              expect(sut.call).to eq([entry.merge(text: "alpha\nbeta")])
            end
          end

          context 'when a part has text but is not a text part' do
            let(:captioned) do
              [
                { 'type' => 'image', 'text' => 'caption' },
                { 'type' => 'text', 'text' => words }
              ]
            end
            let(:rows) { [typed(captioned)] }

            it 'gives no text for it' do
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

          context 'when the list has a nil and a string part' do
            let(:parts) { [nil, 'junk', { 'type' => 'text', 'text' => words }] }
            let(:rows) { [typed(parts)] }

            it 'skips them and keeps the text part' do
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
            let(:rows) do
              [typed(words, stamp, 'origin' => peer, 'isMeta' => true)]
            end

            it 'stays out' do
              expect(sut.call).to eq([])
            end
          end

          context 'when a task notification is a user row' do
            let(:notice) { { 'kind' => 'task-notification' } }
            let(:rows) { [typed(words, stamp, 'origin' => notice)] }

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
            let(:rows) do
              [typed(words, stamp, 'origin' => nil, 'isMeta' => true)]
            end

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

          context 'when a coordinator row has no meta flag' do
            let(:rows) { [typed(words, stamp, 'origin' => coordinator)] }

            it 'stays out' do
              expect(sut.call).to eq([])
            end
          end

          context 'when claude -p runs with the sdk prompt source' do
            let(:rows) do
              [typed(words, stamp, sdk.merge('promptSource' => 'sdk'))]
            end

            it 'stays out' do
              expect(sut.call).to eq([])
            end
          end

          context 'when claude -p runs with no prompt source' do
            let(:rows) do
              [typed(words, stamp, sdk.merge('promptSource' => nil))]
            end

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

          context 'when the slash command tags come in another order' do
            let(:rows) { [typed(turned_slash)] }

            it 'returns the command as typed' do
              expect(sut.call).to eq([entry.merge(text: '/loop 30 mins')])
            end
          end

          context 'when a slash command has no words after it' do
            let(:rows) { [typed(compact)] }

            it 'stays out' do
              expect(sut.call).to eq([])
            end
          end

          context 'when the command envelope has words after it' do
            let(:rows) { [typed("#{slash} trailing words")] }
            let(:expected) { [entry.merge(text: "#{slash} trailing words")] }

            it 'keeps the text as typed' do
              expect(sut.call).to eq(expected)
            end
          end

          context 'when the command envelope has words before it' do
            let(:rows) { [typed("hello #{slash}")] }

            it 'keeps the text as typed' do
              expect(sut.call).to eq([entry.merge(text: "hello #{slash}")])
            end
          end

          context 'when the command args have spaces around them' do
            let(:rows) { [typed(padded_slash)] }

            it 'cuts the spaces' do
              expect(sut.call).to eq([entry.merge(text: '/loop 30 mins')])
            end
          end

          context 'when the command envelope has no command name' do
            let(:rows) { [typed(nameless)] }

            it 'keeps the text as typed' do
              expect(sut.call).to eq([entry.merge(text: nameless)])
            end
          end

          context 'when the text only mentions a command tag' do
            let(:rows) { [typed(mention)] }

            it 'keeps the text as typed' do
              expect(sut.call).to eq([entry.merge(text: mention)])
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
              expect(sut.call).to eq([queued_entry])
            end
          end

          context 'when other words are queued within the window' do
            let(:rows) { [typed(words), queued('second', at: later)] }

            it 'counts both' do
              expect(sut.call).to eq([entry, queued_two])
            end
          end

          context 'when the same words are typed twice within the window' do
            let(:rows) { [typed(words), typed(words, later)] }

            it 'counts both' do
              expect(sut.call).to eq([entry, later_entry])
            end
          end

          context 'when one typed word has two queued twins' do
            let(:last_later) { '2026-12-01T10:00:40.000Z' }
            let(:rows) do
              [
                typed(words), queued(words, at: later),
                queued(words, at: last_later)
              ]
            end
            let(:expected) { [entry, queued_entry.merge(time: last_later)] }

            it 'takes out one twin only and keeps the second queued word' do
              expect(sut.call).to eq(expected)
            end
          end

          context 'when the same words are queued twice within the window' do
            let(:rows) { [queued(words), queued(words, at: later)] }

            it 'counts both' do
              expect(sut.call).to eq([queued_entry, queued_next])
            end
          end

          context 'when the same words are typed and queued after the window' do
            let(:rows) { [typed(words), queued(words, at: much_later)] }

            it 'counts both' do
              expect(sut.call).to eq([entry, queued_last])
            end
          end

          context 'when the same words are queued and typed after the window' do
            let(:rows) { [queued(words), typed(words, much_later)] }

            it 'counts both' do
              expect(sut.call).to eq([queued_entry, last_entry])
            end
          end

          context(
            'when the same words are typed and queued at the window edge'
          ) do
            let(:rows) { [typed(words), queued(words, at: at_window)] }

            it 'counts the first one only' do
              expect(sut.call).to eq([entry])
            end
          end

          context 'when the same words are typed and queued past the window' do
            let(:rows) { [typed(words), queued(words, at: past_window)] }
            let(:expected) { [entry, queued_entry.merge(time: past_window)] }

            it 'counts both' do
              expect(sut.call).to eq(expected)
            end
          end

          context 'when two typed entries meet one queued entry' do
            let(:rows) do
              [typed(words), typed(words, later), queued(words, at: later)]
            end

            it 'the queued entry takes out one typed entry only' do
              expect(sut.call).to eq([entry, later_entry])
            end
          end

          context 'when two queued entries meet one typed entry' do
            let(:rows) do
              [typed(words), queued(words, at: later), queued(words, at: later)]
            end

            it 'the typed entry takes out one queued entry only' do
              expect(sut.call).to eq([entry, queued_next])
            end
          end

          context(
            'when two queued entries meet one typed entry in the other order'
          ) do
            let(:rows) do
              [queued(words), typed(words, later), typed(words, later)]
            end

            it 'the queued entry takes out one typed entry only' do
              expect(sut.call).to eq([queued_entry, later_entry])
            end
          end

          context 'when the same words are typed again much later' do
            let(:rows) { [typed(words), typed(words, much_later)] }

            it 'counts both' do
              expect(sut.call).to eq([entry, last_entry])
            end
          end

          context 'when the file is read as US-ASCII' do
            let(:dashed) { "ship the parser \u2014 Monday" }
            let(:lines) do
              [JSON.generate(typed(dashed)).force_encoding('US-ASCII')]
            end

            it 'reads the UTF-8 text' do
              expect(sut.call).to eq([entry.merge(text: dashed)])
            end
          end

          context 'when a peer message is a user row with no meta flag' do
            let(:rows) { [typed(words, stamp, 'origin' => peer)] }

            it 'stays out' do
              expect(sut.call).to eq([])
            end
          end

          context 'when a cron run is a user row' do
            let(:rows) do
              [typed(words, stamp, 'origin' => { 'kind' => 'cron' })]
            end

            it 'stays out' do
              expect(sut.call).to eq([])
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

          context 'when a queued attachment has a string origin' do
            let(:queued_row) do
              {
                'type' => 'attachment', 'timestamp' => stamp,
                'attachment' => {
                  'type' => 'queued_command', 'prompt' => words,
                  'origin' => 'human'
                }
              }
            end
            let(:rows) { [queued_row] }

            it 'stays out' do
              expect(sut.call).to eq([])
            end
          end

          context 'when an attachment is a string' do
            let(:rows) { [attachment(words)] }

            it 'stays out' do
              expect(sut.call).to eq([])
            end
          end

          context 'when an attachment is nil' do
            let(:rows) { [attachment(nil)] }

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
              expect(sut.call).to eq([queued_entry])
            end
          end

          context 'when the queued prompt is a list of parts' do
            let(:rows) { [queued([{ 'type' => 'text', 'text' => words }])] }

            it 'returns the text of the text part' do
              expect(sut.call).to eq([queued_entry])
            end
          end

          context 'when the origin is a string' do
            let(:rows) { [typed(words, stamp, 'origin' => 'human')] }

            it 'stays out' do
              expect(sut.call).to eq([])
            end
          end

          context 'when the message is a string' do
            let(:rows) { [typed(words, stamp, 'message' => words)] }

            it 'stays out' do
              expect(sut.call).to eq([])
            end
          end

          context 'when the message is nil' do
            let(:rows) { [typed(words, stamp, 'message' => nil)] }

            it 'stays out' do
              expect(sut.call).to eq([])
            end
          end

          context 'when the origin kind is unknown' do
            let(:rows) do
              [typed(words, stamp, 'origin' => { 'kind' => 'weird' })]
            end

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

          context 'when the timestamp is not a time' do
            let(:rows) { [typed(words, 'not a time')] }

            it 'stays out' do
              expect(sut.call).to eq([])
            end
          end

          context 'when the timestamp is a number' do
            let(:rows) { [typed(words, 1_000)] }

            it 'stays out' do
              expect(sut.call).to eq([])
            end
          end

          context 'when a line has invalid UTF-8 bytes' do
            let(:lines) do
              [JSON.generate(typed(words)).b.sub('ship', "ship \xFF".b)]
            end

            it 'scrubs them and keeps the row' do
              expect(sut.call).to eq([entry.merge(text: scrubbed)])
            end
          end

          context 'when the file is empty' do
            let(:lines) { [] }

            it 'returns an empty list' do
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

          context 'when thirty rows have the same time' do
            let(:texts) { (1..30).map { |n| "row #{n}" } }
            let(:rows) { texts.map { |text| typed(text) } }

            it 'keeps them in their order' do
              expect(sut.call.map { |word| word[:text] }).to eq(texts)
            end
          end
        end
      end
    end
  end
end
