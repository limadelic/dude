require_relative '../../spec_helper'
require 'dude/uninstall/settings_cleanup'

module Dude
  class Uninstall
    describe SettingsCleanup do
      let(:file) { Object.new }
      let(:record) { Object.new }
      let(:backup) { Object.new }
      let(:path) { '/s/settings.json' }
      let(:copy) { '/f/settings.json' }
      let(:sut) do
        described_class.new(
          path, 'record', '/f', file: file, backup: backup, record: record
        )
      end
      let(:result) { sut.run }
      let(:kept) { sut.record_left? }
      let(:status) do
        { 'type' => 'command', 'command' => '/x/bin/dude status_line' }
      end
      let(:entry) { { 'type' => 'command', 'command' => '/x/bin/dude recap' } }
      let(:recap) do
        { 'event' => 'PreCompact', 'command' => '/x/bin/dude recap' }
      end
      let(:timed) { entry.merge('timeout' => 5) }
      let(:hook) { { 'hooks' => { 'PreCompact' => [{ 'hooks' => [entry] }] } } }
      let(:user) { { 'theme' => 'dark', 'statusLine' => status }.merge(hook) }
      let(:recorded) { { 'statusLine' => status, 'hooks' => [recap] } }
      let(:writable) { true }
      let(:mine) { { 'type' => 'command', 'command' => '/usr/bin/mine' } }
      let(:event_line) { { 'event' => 'PreCompact', 'command' => 'x' } }
      let(:other_status) { { 'type' => 'command', 'command' => 'x' } }
      let(:status_note) do
        'a dude status line in settings.json, edited or not recorded'
      end
      let(:hooks_note) do
        'dude hook lines in settings.json, edited or not recorded'
      end
      let(:both) { [status_note, hooks_note] }
      let(:on_written) do
        {
          'theme' => 'dark',
          'hooks' => {
            'PreToolUse' => [
              {
                'hooks' => [
                  { 'type' => 'command', 'command' => '/opt/tools/dude minion' }
                ]
              }
            ],
            'PreCompact' => [
              {
                'hooks' => [
                  { 'type' => 'command', 'command' => '/opt/tools/dude recap' }
                ]
              }
            ],
            'SessionStart' => [
              {
                'matcher' => 'compact',
                'hooks' => [
                  { 'type' => 'command', 'command' => '/opt/tools/dude recap' }
                ]
              }
            ]
          }
        }
      end
      let(:on_record) do
        {
          'hooks' => [
            { 'event' => 'PreToolUse', 'command' => '/opt/tools/dude minion' },
            { 'event' => 'PreCompact', 'command' => '/opt/tools/dude recap' },
            {
              'event' => 'SessionStart', 'matcher' => 'compact',
              'command' => '/opt/tools/dude recap'
            }
          ]
        }
      end

      before do
        stub(file).read { user }
        stub(file).writable? { writable }
        stub(record).read { recorded }
      end

      context 'with the record of the statusLine and the hook line' do
        before do
          mock(backup).copy(path, copy).ordered
          mock(file).write({ 'theme' => 'dark' }).ordered
        end

        it('takes out the recorded lines') { expect(result).to eq([]) }
      end

      context 'with a dude hook that stays after the change' do
        let(:other_hook) do
          { 'type' => 'command', 'command' => '/x/bin/dude other' }
        end
        let(:groups) { [{ 'hooks' => [entry, other_hook] }] }
        let(:user) { super().merge('hooks' => { 'PreCompact' => groups }) }
        let(:left_hooks) do
          {
            'theme' => 'dark',
            'hooks' => { 'PreCompact' => [{ 'hooks' => [other_hook] }] }
          }
        end

        before do
          mock(backup).copy(path, copy)
          mock(file).write(left_hooks)
        end

        it('says the dude hook that stays') do
          expect(result).to eq([hooks_note])
        end
      end

      context 'with the lines of the record gone' do
        let(:user) { { 'theme' => 'dark' } }

        it('says the record is no longer needed') { expect(kept).to be false }
      end

      context 'with a null statusLine and no record' do
        let(:user) { { 'theme' => 'dark', 'statusLine' => nil } }
        let(:recorded) { nil }

        before do
          dont_allow(file).write

          dont_allow(backup).copy
        end

        it('keeps the null and changes nothing') { expect(result).to eq([]) }
      end

      context 'with a statusLine that is not the record' do
        let(:recorded) { { 'statusLine' => other_status } }

        before do
          dont_allow(file).write

          dont_allow(backup).copy
        end

        it('keeps it and says so') { expect(result).to eq(both) }
      end

      context 'with a dude hook line that has no record' do
        let(:user) { hook.merge('statusLine' => other_status) }
        let(:recorded) { nil }

        before do
          dont_allow(file).write

          dont_allow(backup).copy
        end

        it('keeps it and says so') { expect(result).to eq([hooks_note]) }
      end

      context 'with a recorded hook line that the user edited' do
        let(:user) do
          { 'hooks' => { 'PreCompact' => [{ 'hooks' => [timed] }] } }
        end
        let(:recorded) { { 'hooks' => [recap] } }

        it('keeps the record, its line is there') { expect(kept).to be true }
      end

      context 'with a statusLine that the user edited' do
        let(:user) { { 'statusLine' => status.merge('padding' => 0) } }
        let(:recorded) { { 'statusLine' => status } }

        it('keeps the record, its command is there') { expect(kept).to be true }
      end

      context 'with a settings.json that is read-only' do
        let(:writable) { false }
        let(:read_only) { 'settings.json is read-only, so its dude lines stay' }

        before do
          dont_allow(file).write

          dont_allow(backup).copy
        end

        it('leaves it and says read-only') { expect(result).to eq([read_only]) }
        it('keeps the record of the read-only file') { expect(kept).to be true }
      end

      context 'with a settings.json that is not valid JSON' do
        let(:user) { nil }
        let(:invalid) { 'settings.json, which is not valid JSON' }

        before do
          dont_allow(file).write

          dont_allow(backup).copy
        end

        it('says so and changes nothing') { expect(result).to eq([invalid]) }
        it('keeps the record, it cannot tell') { expect(kept).to be true }
      end

      context 'with the user own hook and statusLine beside the dude lines' do
        let(:own_group) { { 'hooks' => [mine] } }
        let(:user) do
          {
            'theme' => 'dark', 'statusLine' => mine,
            'hooks' => { 'PreCompact' => [{ 'hooks' => [entry] }, own_group] }
          }
        end
        let(:recorded) { { 'hooks' => [recap] } }
        let(:own_settings) do
          {
            'theme' => 'dark', 'statusLine' => mine,
            'hooks' => { 'PreCompact' => [own_group] }
          }
        end

        before do
          mock(backup).copy(path, copy).ordered
          mock(file).write(own_settings).ordered
        end

        it('keeps the theme and the own lines') { expect(result).to eq([]) }
      end

      context 'with a dude status line and no record' do
        let(:recorded) { nil }

        before do
          dont_allow(file).write

          dont_allow(backup).copy
        end

        it('says both') { expect(result).to eq(both) }
        it('says no record is needed, there is none') do
          expect(kept).to be false
        end
      end

      context 'with a dude hook line edited to a timeout of 5' do
        let(:user) do
          { 'hooks' => { 'PreCompact' => [{ 'hooks' => [timed] }] } }
        end
        let(:recorded) { { 'hooks' => [recap] } }

        before do
          dont_allow(file).write

          dont_allow(backup).copy
        end

        it('says hook') { expect(result).to eq([hooks_note]) }
      end

      context 'with the old minion line' do
        let(:old_command) do
          { 'type' => 'command', 'command' => '/x/bin/dude minion dude' }
        end
        let(:old_minion) do
          { 'matcher' => 'Bash|Edit|Write', 'hooks' => [old_command] }
        end
        let(:old_line) do
          {
            'event' => 'PreToolUse', 'matcher' => 'Bash|Edit|Write',
            'command' => '/x/bin/dude minion dude'
          }
        end
        let(:user) do
          { 'theme' => 'dark', 'hooks' => { 'PreToolUse' => [old_minion] } }
        end

        before do
          mock(backup).copy(path, copy).ordered
          mock(file).write({ 'theme' => 'dark' }).ordered
        end

        context 'with its record' do
          let(:recorded) { { 'hooks' => [old_line] } }

          it('takes the old line out') { expect(result).to eq([]) }
        end

        context 'with no record' do
          let(:recorded) { nil }

          it('takes the old line out too') { expect(result).to eq([]) }
        end
      end

      context 'with the lines that hooks on wrote' do
        let(:user) { on_written }
        let(:recorded) { on_record }

        before do
          mock(backup).copy(path, copy).ordered
          mock(file).write({ 'theme' => 'dark' }).ordered
        end

        it('takes out what hooks on wrote') { expect(result).to eq([]) }
      end

      context 'with the settings that hooks on left' do
        let(:user) { { 'theme' => 'dark' } }
        let(:recorded) { on_record }

        it('says the record of hooks on is not needed') do
          expect(kept).to be false
        end
      end

      context 'beside minion lines that are not ours' do
        let(:walter_cmd) do
          { 'type' => 'command', 'command' => '/x/bin/dude minion walter' }
        end
        let(:walter) { { 'hooks' => [walter_cmd] } }
        let(:other_cmd) do
          { 'type' => 'command', 'command' => '/usr/bin/other minion dude' }
        end
        let(:other_group) do
          { 'matcher' => 'Bash|Edit|Write', 'hooks' => [other_cmd] }
        end
        let(:user) do
          {
            'theme' => 'dark',
            'hooks' => { 'PreToolUse' => [walter, other_group] }
          }
        end
        let(:recorded) { nil }

        before do
          dont_allow(file).write

          dont_allow(backup).copy
        end

        it('keeps them, says the hook') { expect(result).to eq([hooks_note]) }
      end

      context 'with a null where the hooks go' do
        let(:user) { { 'theme' => 'dark', 'hooks' => nil } }
        let(:recorded) { { 'hooks' => [event_line] } }

        before do
          dont_allow(file).write

          dont_allow(backup).copy
        end

        it('takes the null hooks as no groups') { expect(result).to eq([]) }
      end

      context 'with a null event' do
        let(:user) { { 'theme' => 'dark', 'hooks' => { 'PreCompact' => nil } } }
        let(:recorded) { { 'hooks' => [event_line] } }

        before do
          dont_allow(file).write

          dont_allow(backup).copy
        end

        it('takes a null event as no groups') { expect(result).to eq([]) }
      end

      context 'with a hook that has no command' do
        let(:prompt) { { 'type' => 'prompt', 'prompt' => 'x' } }
        let(:group) { { 'hooks' => [prompt] } }
        let(:user) do
          { 'theme' => 'dark', 'hooks' => { 'PreCompact' => [group] } }
        end
        let(:recorded) { nil }

        before do
          dont_allow(file).write

          dont_allow(backup).copy
        end

        it('changes nothing and says nothing') { expect(result).to eq([]) }
      end

      context 'with the file made from the path' do
        let(:sut) do
          described_class.new(
            path, 'record', '/f', backup: backup, record: record
          )
        end

        before { mock(Settings).file(path) { file } }

        it('reads the settings of the path') { expect(kept).to be true }
      end

      context 'with the record made from the record path' do
        let(:sut) do
          described_class.new(path, 'record', '/f', file: file, backup: backup)
        end

        before { mock(Settings).file('record') { record } }

        it('reads the record of the record path') { expect(kept).to be true }
      end

      context 'with the backup made by default' do
        let(:sut) do
          described_class.new(path, 'record', '/f', file: file, record: record)
        end

        before { mock(Backup).new { backup } }

        it('makes the backup of the default') { expect(kept).to be true }
      end
    end
  end
end
