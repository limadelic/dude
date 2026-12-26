require_relative '../../spec_helper'
require 'dude/uninstall/settings_cleanup'
require 'dude/hooks'
require 'tmpdir'
require 'fileutils'

describe Dude::Uninstall::SettingsCleanup do
  around do |example|
    Dir.mktmpdir do |dir|
      @dir = File.realpath(dir)
      FileUtils.mkdir_p(folder)
      example.run
    end
  end

  let(:path) { File.join(@dir, 'settings.json') }
  let(:record) { File.join(@dir, 'dude', 'settings.json') }
  let(:folder) { File.join(@dir, 'folder') }
  let(:status) {
    { 'type' => 'command', 'command' => '/x/bin/dude status_line' }
  }
  let(:entry) { { 'type' => 'command', 'command' => '/x/bin/dude recap' } }
  let(:hook) { { 'hooks' => { 'PreCompact' => [{ 'hooks' => [entry] }] } } }
  let(:user) { { 'theme' => 'dark', 'statusLine' => status }.merge(hook) }

  def write(file, data)
    FileUtils.mkdir_p(File.dirname(file))
    File.write(file, JSON.pretty_generate(data) + "\n")
  end

  def read(file) = JSON.parse(File.read(file))

  def cleanup = described_class.new(path, record, folder)

  def run_cleanup = cleanup.run

  context 'with a record of the statusLine and the hook line' do
    before do
      write(path, user)
      write(
        record, 'statusLine' => status, 'hooks' => [
          { 'event' => 'PreCompact', 'command' => '/x/bin/dude recap' }
        ]
      )
    end

    it 'takes out what the record holds and keeps the rest' do
      expect(run_cleanup).to eq([])
      expect(read(path)).to eq('theme' => 'dark')
    end

    it 'copies the settings from before into the folder' do
      run_cleanup
      expect(read(File.join(folder, 'settings.json'))).to eq(user)
    end

    it 'leaves a settings.json.bak of the user alone' do
      File.write(File.join(@dir, 'settings.json.bak'), 'mine')
      run_cleanup
      expect(File.read(File.join(@dir, 'settings.json.bak'))).to eq('mine')
    end

    it 'says the record is no longer needed once its lines are gone' do
      sut = cleanup
      sut.run
      expect(sut.record_left?).to be false
    end
  end

  context 'with a statusLine that is not the record' do
    before do
      write(path, user)
      write(record, 'statusLine' => { 'type' => 'command', 'command' => 'x' })
    end

    it 'keeps it and says it is edited or not recorded' do
      expect(run_cleanup).to eq(
        [
          'a dude status line in settings.json, edited or not recorded',
          'dude hook lines in settings.json, edited or not recorded'
        ]
      )
      expect(read(path)).to eq(user)
    end
  end

  context 'with a dude hook line that has no record' do
    let(:user) do
      hook.merge('statusLine' => { 'type' => 'command', 'command' => 'x' })
    end

    before { write(path, user) }

    it 'keeps it and says so' do
      expect(run_cleanup).to eq(
        [
          'dude hook lines in settings.json, edited or not recorded'
        ]
      )
      expect(read(path)).to eq(user)
    end
  end

  context 'with a recorded hook line that the user edited' do
    let(:user) do
      hook.merge('statusLine' => status.merge('padding' => 0))
    end

    before do
      write(
        path, user.merge(
          'hooks' => {
            'PreCompact' => [{ 'hooks' => [entry.merge('timeout' => 5)] }]
          }
        )
      )
      write(
        record, 'hooks' => [
          { 'event' => 'PreCompact', 'command' => '/x/bin/dude recap' }
        ]
      )
    end

    it 'keeps the record, since its line is still there' do
      sut = cleanup
      sut.run
      expect(sut.record_left?).to be true
    end
  end

  context 'with a settings.json that is read-only' do
    before do
      write(path, user)
      write(record, 'statusLine' => status)
      File.chmod(0o444, path)
    end

    after { File.chmod(0o644, path) }

    it 'leaves the file as it is and says it is read-only' do
      expect(run_cleanup).to eq(
        ['settings.json is read-only, so its dude lines stay']
      )
      expect(read(path)).to eq(user)
    end

    it 'keeps the record, since its line is still there' do
      sut = cleanup
      sut.run
      expect(sut.record_left?).to be true
    end
  end

  context 'with a settings.json that is not valid JSON' do
    before { File.write(path, '{ nope') }

    it 'says so and changes nothing' do
      expect(run_cleanup).to eq(['settings.json, which is not valid JSON'])
      expect(File.read(path)).to eq('{ nope')
    end

    it 'keeps the record, since it cannot tell' do
      sut = cleanup
      sut.run
      expect(sut.record_left?).to be true
    end
  end

  context 'with the user own hook and statusLine beside the dude lines' do
    let(:mine) { { 'type' => 'command', 'command' => '/usr/bin/mine' } }
    let(:user) do
      {
        'theme' => 'dark',
        'statusLine' => mine,
        'hooks' => {
          'PreCompact' => [{ 'hooks' => [entry] }, { 'hooks' => [mine] }]
        }
      }
    end

    before do
      write(path, user)
      write(
        record, 'hooks' => [
          { 'event' => 'PreCompact', 'command' => '/x/bin/dude recap' }
        ]
      )
    end

    it 'keeps the theme, the own hook and the own statusLine' do
      expect(run_cleanup).to eq([])
      expect(read(path)).to eq(
        'theme' => 'dark',
        'statusLine' => mine,
        'hooks' => { 'PreCompact' => [{ 'hooks' => [mine] }] }
      )
    end
  end

  context 'with a dude status line and no record' do
    before { write(path, user) }

    it 'keeps the settings as they were, byte for byte' do
      was = File.binread(path)
      expect(run_cleanup).to eq(
        [
          'a dude status line in settings.json, edited or not recorded',
          'dude hook lines in settings.json, edited or not recorded'
        ]
      )
      expect(File.binread(path)).to eq(was)
    end
  end

  context 'with a dude hook line edited to a timeout of 5' do
    let(:user) do
      {
        'theme' => 'dark',
        'hooks' => {
          'PreCompact' => [{ 'hooks' => [entry.merge('timeout' => 5)] }]
        }
      }
    end

    before do
      write(path, user)
      write(
        record, 'hooks' => [
          { 'event' => 'PreCompact', 'command' => '/x/bin/dude recap' }
        ]
      )
    end

    it 'keeps the settings as they were, byte for byte, and says so' do
      was = File.binread(path)
      expect(run_cleanup).to eq(
        ['dude hook lines in settings.json, edited or not recorded']
      )
      expect(File.binread(path)).to eq(was)
    end
  end

  context 'with the old minion line' do
    let(:old_command) { '/x/bin/dude minion dude' }
    let(:old_minion) do
      {
        'matcher' => 'Bash|Edit|Write',
        'hooks' => [{ 'type' => 'command', 'command' => old_command }]
      }
    end
    let(:user) do
      { 'theme' => 'dark', 'hooks' => { 'PreToolUse' => [old_minion] } }
    end
    let(:old_line) do
      {
        'event' => 'PreToolUse', 'matcher' => 'Bash|Edit|Write',
        'command' => old_command
      }
    end

    context 'with its record' do
      before do
        write(path, user)
        write(record, 'hooks' => [old_line])
      end

      it 'takes the old line out' do
        expect(run_cleanup).to eq([])
        expect(read(path)).to eq('theme' => 'dark')
      end
    end

    context 'then on of the new gem' do
      before do
        write(path, user)
        write(record, 'hooks' => [old_line])
        Dude::Hooks.new(
          bin: '/x/bin/dude', path: path, record: Dude::Settings::SettingsRecord.new(record)
        ).run(%w[on])
      end

      it 'takes the new line out and nothing of ours stays' do
        sut = cleanup
        expect(sut.run).to eq([])
        expect(read(path)).to eq('theme' => 'dark')
        expect(sut.record_left?).to be false
      end
    end

    context 'with no record' do
      before { write(path, user) }

      it 'takes the old line out too' do
        expect(run_cleanup).to eq([])
        expect(read(path)).to eq('theme' => 'dark')
      end
    end

    context 'beside minion lines that are not ours' do
      let(:walter) do
        {
          'hooks' => [
            { 'type' => 'command', 'command' => '/x/bin/dude minion walter' }
          ]
        }
      end
      let(:other) do
        {
          'matcher' => 'Bash|Edit|Write',
          'hooks' => [
            { 'type' => 'command', 'command' => '/usr/bin/other minion dude' }
          ]
        }
      end
      let(:user) do
        { 'theme' => 'dark', 'hooks' => { 'PreToolUse' => [walter, other] } }
      end

      before { write(path, user) }

      it 'keeps them and says the dude line is not recorded' do
        expect(run_cleanup).to eq(
          ['dude hook lines in settings.json, edited or not recorded']
        )
        expect(read(path)).to eq(user)
      end
    end
  end

  context 'with a null where the hooks go' do
    let(:nothing) { { 'theme' => 'dark', 'hooks' => nil } }
    let(:null_event) do
      { 'theme' => 'dark', 'hooks' => { 'PreCompact' => nil } }
    end

    before do
      write(record, 'hooks' => [{ 'event' => 'PreCompact', 'command' => 'x' }])
    end

    it 'takes the hooks null as no groups and keeps them' do
      write(path, nothing)
      expect(run_cleanup).to eq([])
      expect(read(path)).to eq(nothing)
    end

    it 'takes a null event as no groups and keeps it' do
      write(path, null_event)
      expect(run_cleanup).to eq([])
      expect(read(path)).to eq(null_event)
    end
  end
end
