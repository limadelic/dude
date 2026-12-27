require_relative '../../spec_helper'
require 'dude/settings/settings_record'
require 'tmpdir'

describe Dude::Settings::SettingsRecord do
  include RR::DSL

  around do |example|
    Dir.mktmpdir do |dir|
      @dir = File.realpath(dir)
      example.run
    end
  end

  let(:path) { File.join(@dir, 'dude', 'settings.json') }
  let(:sut) { described_class.new(path) }
  let(:entry) {
    { 'type' => 'command', 'command' => '/opt/dude bar', 'padding' => 0 }
  }
  let(:recap_command) { { 'command' => '/opt/dude recap' } }
  let(:recap) { { 'event' => 'PreCompact', 'command' => '/opt/dude recap' } }

  def record
    JSON.parse(File.read(path))
  end

  def write(text)
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, text)
  end

  describe '.hook_lines' do
    it 'is empty with no hooks' do
      expect(described_class.hook_lines({})).to eq([])
    end

    it 'is empty when hooks is null' do
      expect(described_class.hook_lines('hooks' => nil)).to eq([])
    end

    it 'is empty when an event is null' do
      settings = { 'hooks' => { 'PreCompact' => nil } }
      expect(described_class.hook_lines(settings)).to eq([])
    end

    it 'has one line per command with its event and matcher' do
      settings = {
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
      expect(described_class.hook_lines(settings)).to eq(
        [
          { 'event' => 'PreToolUse', 'matcher' => 'Bash', 'command' => 'a' },
          { 'event' => 'PreToolUse', 'matcher' => 'Bash', 'command' => 'b' },
          { 'event' => 'PreCompact', 'command' => 'c' }
        ]
      )
    end
  end

  describe '#statusline' do
    it 'writes the entry under statusLine as pretty JSON' do
      sut.statusline(entry)
      expect(record).to eq('statusLine' => entry)
      expect(File.read(path)).to end_with("}\n")
    end

    it 'replaces a status line that is there' do
      write(JSON.generate('statusLine' => { 'command' => 'old' }))
      sut.statusline(entry)
      expect(record).to eq('statusLine' => entry)
    end

    it 'writes a new record over one that is not valid JSON' do
      write('{ "statusLine":')
      sut.statusline(entry)
      expect(record).to eq('statusLine' => entry)
    end
  end

  describe '#forget_statusline' do
    it 'removes the file when the status line was the only part' do
      sut.statusline(entry)
      sut.forget_statusline
      expect(File.exist?(path)).to be(false)
    end

    it 'keeps the hooks' do
      sut.statusline(entry)
      sut.add_hooks(
        {},
        'hooks' => { 'PreCompact' => [{ 'hooks' => [recap_command] }] }
      )
      sut.forget_statusline
      expect(record).to eq('hooks' => [recap])
    end

    it 'writes nothing when there is no record' do
      sut.forget_statusline
      expect(File.exist?(path)).to be(false)
    end
  end

  describe '#add_hooks' do
    let(:after) do
      { 'hooks' => { 'PreCompact' => [{ 'hooks' => [recap_command] }] } }
    end

    it 'records the lines that are new in the settings after' do
      sut.add_hooks({}, after)
      expect(record).to eq('hooks' => [recap])
    end

    it 'records no line that was there before' do
      sut.add_hooks(after, after)
      expect(File.exist?(path)).to be(false)
    end

    it 'keeps a recorded line that is still in the settings' do
      write(JSON.generate('hooks' => [recap]))
      sut.add_hooks(after, after)
      expect(File.exist?(path)).to be(true)
      expect(record).to eq('hooks' => [recap])
    end

    it 'drops a recorded line that is gone from the settings' do
      write(
        JSON.generate(
          'hooks' => [
            {
              'event' => 'PreToolUse',
              'command' => '/old/dude minion dude'
            }
          ]
        )
      )
      sut.add_hooks({}, after)
      expect(record).to eq('hooks' => [recap])
    end

    it 'keeps the status line' do
      sut.statusline(entry)
      sut.add_hooks({}, after)
      expect(record).to eq('statusLine' => entry, 'hooks' => [recap])
    end
  end

  describe '#forget_hooks' do
    context 'with a record that cannot be read' do
      let(:file) { Object.new }

      before do
        stub(Dude::Settings::SettingsFile).new(path) { file }
        stub(file).read { nil }
        stub(File).exist?(path) { true }
        dont_allow(file).write
        dont_allow(File).delete
      end

      it('writes and deletes nothing') { sut.forget_hooks }
    end

    it 'removes the hooks and keeps the status line' do
      sut.statusline(entry)
      write(JSON.generate('statusLine' => entry, 'hooks' => [recap]))
      sut.forget_hooks
      expect(record).to eq('statusLine' => entry)
    end

    it 'removes the file when the hooks were the only part' do
      write(JSON.generate('hooks' => [recap]))
      sut.forget_hooks
      expect(File.exist?(path)).to be(false)
    end

    it 'writes nothing when there is no record' do
      sut.forget_hooks
      expect(File.exist?(path)).to be(false)
    end
  end
end
