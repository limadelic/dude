require_relative '../../spec_helper'
require 'dude/settings/settings_record'

module Dude
  module Settings
    describe SettingsRecord do
      let(:path) { '/h/dude/settings.json' }
      let(:store) { Object.new }
      let(:exists) { true }
      let(:record) { {} }
      let(:sut) { described_class.new(path) }
      let(:entry) do
        { 'type' => 'command', 'command' => '/opt/dude bar', 'padding' => 0 }
      end
      let(:old) { { 'command' => 'old' } }
      let(:recap_hook) { { 'command' => '/opt/dude recap' } }
      let(:recap) do
        { 'event' => 'PreCompact', 'command' => '/opt/dude recap' }
      end
      let(:gone) do
        { 'event' => 'PreToolUse', 'command' => '/old/dude minion dude' }
      end
      let(:after) do
        { 'hooks' => { 'PreCompact' => [{ 'hooks' => [recap_hook] }] } }
      end

      before do
        stub(SettingsFile).new(path) { store }
        stub(store).read { record }
        stub(Files).exist?(path) { exists }
      end

      describe '.hook_lines' do
        subject { described_class.hook_lines(settings) }

        [
          ['no hooks', {}],
          ['null hooks', { 'hooks' => nil }],
          ['a null event', { 'hooks' => { 'PreCompact' => nil } }],
          ['a group with no hooks', { 'hooks' => { 'PreCompact' => [{}] } }]
        ].each do |name, data|
          context "with #{name}" do
            let(:settings) { data }

            it('is empty') { expect(subject).to eq([]) }
          end
        end

        context 'with commands under two events' do
          let(:settings) do
            {
              'hooks' => {
                'PreToolUse' => [
                  {
                    'matcher' => 'Bash',
                    'hooks' => [{ 'command' => 'a' }, { 'command' => 'b' }]
                  }
                ],
                'PreCompact' => [{ 'hooks' => [{ 'command' => 'c' }] }]
              }
            }
          end
          let(:lines) do
            [
              {
                'event' => 'PreToolUse',
                'matcher' => 'Bash',
                'command' => 'a'
              },
              {
                'event' => 'PreToolUse',
                'matcher' => 'Bash',
                'command' => 'b'
              },
              { 'event' => 'PreCompact', 'command' => 'c' }
            ]
          end

          it('has a line per command') { expect(subject).to eq(lines) }
        end
      end

      describe '#statusline' do
        context 'with no record' do
          before { mock(store).write({ 'statusLine' => entry }) }

          it('writes the entry under statusLine') { sut.statusline(entry) }
        end

        context 'with a status line that is there' do
          let(:record) { { 'statusLine' => old } }

          before { mock(store).write({ 'statusLine' => entry }) }

          it('replaces it') { sut.statusline(entry) }
        end

        context 'with a record that is not valid JSON' do
          let(:record) { nil }

          before { mock(store).write({ 'statusLine' => entry }) }

          it('writes a new record over it') { sut.statusline(entry) }
        end
      end

      describe 'the pictures of a dude' do
        let(:pictures) { { 'pictures' => ['walter'] } }

        context 'with a status line' do
          let(:record) { pictures }

          before { mock(store).write(pictures.merge('statusLine' => entry)) }

          it('keeps them') { sut.statusline(entry) }
        end

        context 'with the status line gone' do
          let(:record) { pictures.merge('statusLine' => entry) }

          before { mock(store).write(pictures) }

          it('keeps them') { sut.forget_bar }
        end

        context 'with hooks added' do
          let(:record) { pictures }

          before { mock(store).write(pictures.merge('hooks' => [recap])) }

          it('keeps them') { sut.add_hooks({}, after) }
        end

        context 'with hooks gone' do
          let(:record) { pictures.merge('hooks' => [recap]) }

          before { mock(store).write(pictures) }

          it('keeps them') { sut.forget_hooks }
        end
      end

      describe '#part' do
        let(:timeout) { { 'default' => 7 } }

        context 'with the part in the record' do
          let(:record) { { 'timeout' => timeout } }

          it('is read') { expect(sut.part('timeout')).to eq timeout }
        end

        context 'with no such part' do
          it('is nil') { expect(sut.part('timeout')).to be_nil }
        end
      end

      describe '#put' do
        let(:timeout) { { 'default' => 7 } }
        let(:kept) { { 'pictures' => ['walter'] } }

        context 'with a part set' do
          let(:record) { kept }

          before { mock(store).write(kept.merge('timeout' => timeout)) }

          it('keeps the rest') { sut.put('timeout', timeout) }
        end

        context 'with an empty value' do
          let(:record) { kept.merge('timeout' => timeout) }

          before { mock(store).write(kept) }

          it('cuts the part') { sut.put('timeout', nil) }
        end

        context 'when the last part is cut' do
          let(:record) { { 'timeout' => timeout } }

          before { mock(Files).delete(path) }

          it('removes the file') { sut.put('timeout', nil) }
        end

        context 'when nothing changes' do
          before do
            dont_allow(store).write
            dont_allow(Files).delete
          end

          it('writes nothing') { sut.put('timeout', nil) }
        end
      end

      describe '#forget_bar' do
        context 'when the status line is the only part' do
          let(:record) { { 'statusLine' => entry } }

          before { mock(Files).delete(path) }

          it('removes the file') { sut.forget_bar }
        end

        context 'when the hooks are there too' do
          let(:record) { { 'statusLine' => entry, 'hooks' => [recap] } }

          before { mock(store).write({ 'hooks' => [recap] }) }

          it('keeps the hooks') { sut.forget_bar }
        end

        context 'when the file is already gone' do
          let(:record) { { 'statusLine' => entry } }
          let(:exists) { false }

          before { dont_allow(Files).delete }

          it('deletes nothing') { sut.forget_bar }
        end

        context 'with no record' do
          before do
            dont_allow(store).write
            dont_allow(Files).delete
          end

          it('writes nothing') { sut.forget_bar }
        end
      end

      describe '#add_hooks' do
        context 'with no record' do
          before { mock(store).write({ 'hooks' => [recap] }) }

          it('records the lines that are new') { sut.add_hooks({}, after) }
        end

        context 'when the line was there before' do
          before do
            dont_allow(store).write
            dont_allow(Files).delete
          end

          it('records no line that was there') { sut.add_hooks(after, after) }
        end

        context 'with a recorded line that is still there' do
          let(:record) { { 'hooks' => [recap] } }

          before { dont_allow(store).write }

          it('keeps it') { sut.add_hooks(after, after) }
        end

        context 'with a recorded line that is also new' do
          let(:record) { { 'hooks' => [recap] } }

          before { dont_allow(store).write }

          it('records a line once when kept and new') do
            sut.add_hooks({}, after)
          end
        end

        context 'when a recorded line is gone' do
          let(:record) { { 'hooks' => [gone] } }

          before { mock(store).write({ 'hooks' => [recap] }) }

          it('drops it and records the new line') { sut.add_hooks({}, after) }
        end

        context 'when the only recorded line is gone' do
          let(:record) { { 'hooks' => [gone] } }

          before { mock(Files).delete(path) }

          it('removes the file') { sut.add_hooks({}, {}) }
        end

        context 'with a status line' do
          let(:record) { { 'statusLine' => entry } }

          before do
            mock(store).write({ 'statusLine' => entry, 'hooks' => [recap] })
          end

          it('keeps the status line') { sut.add_hooks({}, after) }
        end

        context 'with null hooks in the record' do
          let(:record) { { 'hooks' => nil } }

          before { mock(store).write({ 'hooks' => [recap] }) }

          it('records the new line over the null') { sut.add_hooks({}, after) }
        end
      end

      describe '#forget_hooks' do
        context 'with a record that cannot be read' do
          let(:record) { nil }

          before do
            dont_allow(store).write
            dont_allow(Files).delete
          end

          it('writes and deletes nothing') { sut.forget_hooks }
        end

        context 'with a status line and hooks' do
          let(:record) { { 'statusLine' => entry, 'hooks' => [recap] } }

          before { mock(store).write({ 'statusLine' => entry }) }

          it('removes the hooks and keeps the status line') { sut.forget_hooks }
        end

        context 'when the hooks are the only part' do
          let(:record) { { 'hooks' => [recap] } }

          before { mock(Files).delete(path) }

          it('removes the file') { sut.forget_hooks }
        end

        context 'with no record' do
          before do
            dont_allow(store).write
            dont_allow(Files).delete
          end

          it('writes nothing') { sut.forget_hooks }
        end
      end

      describe 'the default path' do
        let(:sut) { described_class.new }

        before do
          mock(Env).claude { '/h' }
        end

        it('keeps the record under the home') { sut.forget_bar }
      end

      describe 'the default files' do
        let(:sut) { described_class.new(path) }
        let(:record) { { 'statusLine' => entry } }

        before do
          mock(Files).exist?(path) { true }
          mock(Files).delete(path)
        end

        it('deletes the file through File') { sut.forget_bar }
      end
    end
  end
end
