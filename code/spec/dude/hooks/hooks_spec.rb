require_relative '../../spec_helper'
require 'dude/hooks'
require 'tmpdir'

describe Dude::Hooks do
  around do |example|
    Dir.mktmpdir do |dir|
      @dir = File.realpath(dir)
      example.run
    end
  end

  let(:bin) { '/opt/tools/dude' }
  let(:path) { File.join(@dir, 'settings.json') }
  let(:record) { Dude::Settings::SettingsRecord.new(File.join(@dir, 'dude', 'settings.json')) }
  let(:sut) { described_class.new(bin: bin, path: path, record: record) }
  let(:mine) { { 'type' => 'command', 'command' => 'mine save' } }
  let(:wide) { { 'matcher' => 'auto|manual', 'hooks' => [recap] } }
  let(:recap) { { 'type' => 'command', 'command' => "#{bin} recap" } }
  let(:ours_recap) { { 'type' => 'command', 'command' => "#{bin} recap" } }
  let(:ours_minion) do
    { 'type' => 'command', 'command' => "#{bin} minion" }
  end

  def settings(data)
    File.write(path, JSON.generate(data))
  end

  def read_settings
    JSON.parse(File.read(path))
  end

  it 'prints usage and exits 1 for any other word' do
    expect { sut.run(%w[nope]) }
      .to raise_error(SystemExit, 'Usage: dude hooks [on|off]')
  end

  it 'prints usage and exits 1 with no word' do
    expect { sut.run([]) }.to raise_error(SystemExit, /Usage/)
  end

  it 'puts the three hooks in when there is no settings file' do
    expect { sut.run(%w[on]) }.to output("hooks are on\n").to_stdout
    expect(read_settings['hooks'].keys)
      .to eq(%w[PreToolUse PreCompact SessionStart])
    expect(read_settings.dig('hooks', 'PreToolUse'))
      .to eq([{ 'hooks' => [ours_minion] }])
    expect(read_settings.dig('hooks', 'PreCompact'))
      .to eq([{ 'hooks' => [ours_recap] }])
    expect(read_settings.dig('hooks', 'SessionStart'))
      .to eq([{ 'matcher' => 'compact', 'hooks' => [ours_recap] }])
  end

  it 'says on already and changes no file the second time' do
    sut.run(%w[on])
    before = File.read(path)
    expect { sut.run(%w[on]) }.to output("hooks are on already\n").to_stdout
    expect(File.read(path)).to eq(before)
  end

  it 'takes the three hooks out and gives back the first settings' do
    settings('theme' => 'dark')
    sut.run(%w[on])
    expect { sut.run(%w[off]) }.to output("hooks are off\n").to_stdout
    expect(read_settings).to eq('theme' => 'dark')
  end

  it 'keeps the env of the user after on and then off' do
    settings('env' => { 'CLAUDE_X' => '1' })
    sut.run(%w[on])
    sut.run(%w[off])
    expect(read_settings).to eq('env' => { 'CLAUDE_X' => '1' })
  end

  it 'says off already and changes no file when there are no hooks' do
    settings('theme' => 'dark')
    expect { sut.run(%w[off]) }.to output("hooks are off already\n").to_stdout
    expect(read_settings).to eq('theme' => 'dark')
  end

  it 'makes no settings file on off' do
    expect { sut.run(%w[off]) }.to output("hooks are off already\n").to_stdout
    expect(File.exist?(path)).to be(false)
  end

  it 'keeps the user hook on the same event and adds ours after it' do
    %w[PreToolUse PreCompact SessionStart].each do |event|
      settings('hooks' => { event => [{ 'hooks' => [mine] }] })
      sut.run(%w[on])
      groups = read_settings.dig('hooks', event)
      expect(groups.first).to eq('hooks' => [mine])
      expect(groups.size).to eq(2)
      sut.run(%w[off])
    end
  end

  it 'moves a recap out of a wider matcher to one bare line on PreCompact' do
    settings('hooks' => { 'PreCompact' => [wide] })
    sut.run(%w[on])
    expect(read_settings.dig('hooks', 'PreCompact'))
      .to eq([{ 'hooks' => [recap] }])
  end

  it 'leaves the user line with a wider matcher on off' do
    line = { 'matcher' => 'startup|resume|compact', 'hooks' => [recap] }
    settings('hooks' => { 'SessionStart' => [line] })
    sut.run(%w[on])
    sut.run(%w[off])
    expect(read_settings).to eq('hooks' => { 'SessionStart' => [line] })
  end

  it 'takes out only our group and keeps the other keys' do
    user = { 'PreToolUse' => [{ 'matcher' => 'Read', 'hooks' => [mine] }] }
    settings('hooks' => user, 'theme' => 'dark')
    sut.run(%w[on])
    sut.run(%w[off])
    expect(read_settings).to eq('hooks' => user, 'theme' => 'dark')
  end

  it 'changes nothing and exits 1 when settings are not valid JSON' do
    File.write(path, '{ "theme": ')
    expect { sut.run(%w[on]) }
      .to raise_error(SystemExit, 'settings.json is not valid JSON')
    expect(File.read(path)).to eq('{ "theme": ')
  end
  context "with a user line that does not cover ours" do
    def user(event, matcher, word = "#{bin} recap")
      line = { "type" => "command", "command" => word }
      group = { "matcher" => matcher, "hooks" => [line] }
      settings("hooks" => { event => [group] })
    end

    it "adds ours for startup on SessionStart" do
      user("SessionStart", "startup")
      sut.run(%w[on])
      expect(read_settings.dig("hooks", "SessionStart").size).to eq(2)
    end

    it "adds ours for Bash on PreToolUse" do
      user("PreToolUse", "Bash", "dude minion dude")
      sut.run(%w[on])
      expect(read_settings.dig("hooks", "PreToolUse").size).to eq(2)
    end

    it "moves ours from a manual group to one bare line on PreCompact" do
      user("PreCompact", "manual")
      sut.run(%w[on])
      expect(read_settings.dig('hooks', 'PreCompact'))
        .to eq([{ 'hooks' => [ours_recap] }])
    end

    it "adds nothing for a star matcher" do
      user("SessionStart", "*")
      sut.run(%w[on])
      expect(read_settings.dig("hooks", "SessionStart").size).to eq(1)
    end

    it "moves a bare recap out of auto and manual to one bare line" do
      user("PreCompact", "auto|manual", "dude recap")
      sut.run(%w[on])
      expect(read_settings.dig("hooks", "PreCompact"))
        .to eq([{ 'hooks' => [ours_recap] }])
    end

    it "moves a full path recap out of auto and manual to one bare line" do
      user("PreCompact", "auto|manual", "/opt/homebrew/bin/dude recap")
      sut.run(%w[on])
      expect(read_settings.dig("hooks", "PreCompact"))
        .to eq([{ 'hooks' => [ours_recap] }])
    end
  end

  context 'with a PreCompact recap on a matcher that is only part of it' do
    let(:manual) { { 'matcher' => 'manual', 'hooks' => [recap] } }
    let(:auto) { { 'matcher' => 'auto', 'hooks' => [recap] } }

    it 'puts one bare recap in place of a manual only group' do
      settings('hooks' => { 'PreCompact' => [manual] })
      sut.run(%w[on])
      expect(read_settings.dig('hooks', 'PreCompact'))
        .to eq([{ 'hooks' => [ours_recap] }])
    end

    it 'puts one bare recap in place of an auto only group' do
      settings('hooks' => { 'PreCompact' => [auto] })
      sut.run(%w[on])
      expect(read_settings.dig('hooks', 'PreCompact'))
        .to eq([{ 'hooks' => [ours_recap] }])
    end

    it 'keeps one bare recap when a manual only group is beside it' do
      bare = { 'hooks' => [recap] }
      settings('hooks' => { 'PreCompact' => [bare, manual] })
      sut.run(%w[on])
      expect(read_settings.dig('hooks', 'PreCompact')).to eq([bare])
    end

    it 'takes a full path dude recap out of a manual only group' do
      full = '/opt/homebrew/bin/dude recap'
      line = { 'type' => 'command', 'command' => full }
      group = { 'matcher' => 'manual', 'hooks' => [line] }
      settings('hooks' => { 'PreCompact' => [group] })
      sut.run(%w[on])
      expect(read_settings.dig('hooks', 'PreCompact'))
        .to eq([{ 'hooks' => [ours_recap] }])
    end

    it 'keeps the user hook and the matcher of a shared manual group' do
      group = { 'matcher' => 'manual', 'hooks' => [mine, recap] }
      settings('hooks' => { 'PreCompact' => [group] })
      sut.run(%w[on])
      expect(read_settings.dig('hooks', 'PreCompact')).to eq(
        [
          { 'matcher' => 'manual', 'hooks' => [mine] },
          { 'hooks' => [ours_recap] }
        ]
      )
    end

    it 'keeps a recap with words in a manual only group' do
      words = { 'type' => 'command', 'command' => "#{bin} recap extra" }
      group = { 'matcher' => 'manual', 'hooks' => [words] }
      settings('hooks' => { 'PreCompact' => [group] })
      sut.run(%w[on])
      expect(read_settings.dig('hooks', 'PreCompact')).to eq(
        [group, { 'hooks' => [ours_recap] }]
      )
    end

    it 'changes no byte on the second on' do
      settings('hooks' => { 'PreCompact' => [manual] })
      sut.run(%w[on])
      before = File.read(path)
      expect { sut.run(%w[on]) }.to output("hooks are on already\n").to_stdout
      expect(File.read(path)).to eq(before)
    end
  end

  context 'with our exact matcher holding a user line too' do
    let(:ours_bash) do
      { 'type' => 'command', 'command' => "#{bin} minion dude" }
    end
    let(:bash_group) do
      { 'matcher' => 'Bash|Edit|Write', 'hooks' => [mine, ours_bash] }
    end

    it 'takes our entry out and keeps the user line and the group' do
      settings('hooks' => { 'PreToolUse' => [bash_group] })
      sut.run(%w[off])
      kept = { 'matcher' => 'Bash|Edit|Write', 'hooks' => [mine] }
      expect(read_settings).to eq('hooks' => { 'PreToolUse' => [kept] })
    end
  end

  context 'with a dude path that is gone in our exact group' do
    let(:old_line) do
      { 'type' => 'command', 'command' => '/old/bin/dude minion dude' }
    end
    let(:old_group) do
      { 'matcher' => 'Bash|Edit|Write', 'timeout' => 5, 'hooks' => [old_line] }
    end

    it 'turns our old line into the new one and says on' do
      settings('hooks' => { 'PreToolUse' => [old_group] })
      expect { sut.run(%w[on]) }.to output("hooks are on\n").to_stdout
      expect(read_settings.dig('hooks', 'PreToolUse'))
        .to eq([{ 'hooks' => [ours_minion] }])
    end

    it 'keeps one new line when on runs over the old and the new line' do
      both = [old_group, { 'hooks' => [ours_minion] }]
      settings('hooks' => { 'PreToolUse' => both })
      sut.run(%w[on])
      expect(read_settings.dig('hooks', 'PreToolUse'))
        .to eq([{ 'hooks' => [ours_minion] }])
    end

    it 'takes out the old and the new line on off' do
      both = [old_group, { 'hooks' => [ours_minion] }]
      settings('hooks' => { 'PreToolUse' => both })
      sut.run(%w[off])
      expect(read_settings).to eq({})
    end

    it 'keeps a minion line of another name' do
      line = { 'type' => 'command', 'command' => "#{bin} minion walter" }
      other = { 'hooks' => [line] }
      settings('hooks' => { 'PreToolUse' => [other] })
      sut.run(%w[on])
      sut.run(%w[off])
      expect(read_settings).to eq('hooks' => { 'PreToolUse' => [other] })
    end

    it 'says on already and changes no byte with the current path' do
      sut.run(%w[on])
      before = File.read(path)
      expect { sut.run(%w[on]) }.to output("hooks are on already\n").to_stdout
      expect(File.read(path)).to eq(before)
    end
  end

  context 'with off on settings that hold no hook of ours' do
    it 'changes no byte with an empty hooks object' do
      File.write(path, '{ "hooks": {} }')
      before = File.read(path)
      expect { sut.run(%w[off]) }.to output("hooks are off already\n").to_stdout
      expect(File.read(path)).to eq(before)
    end

    it 'keeps a user recap with a command that is not dude' do
      line = { 'type' => 'command', 'command' => '/usr/local/bin/mine recap' }
      settings('hooks' => { 'PreCompact' => [{ 'hooks' => [line] }] })
      before = File.read(path)
      sut.run(%w[off])
      expect(File.read(path)).to eq(before)
    end
  end
  context 'with an old dude path in a group that is not ours to aim' do
    let(:old) {
      { 'type' => 'command', 'command' => '/old/bin/dude minion dude' }
    }
    let(:star) { { 'matcher' => '*', 'hooks' => [old] } }
    let(:ours) { { 'matcher' => 'Bash|Edit|Write', 'hooks' => [ours_line] } }
    let(:ours_line) {
      { 'type' => 'command', 'command' => "#{bin} minion" }
    }

    it 'leaves the star group and adds ours beside it' do
      settings('hooks' => { 'PreToolUse' => [star] })
      expect { sut.run(%w[on]) }.to output("hooks are on\n").to_stdout
      expect(read_settings.dig('hooks', 'PreToolUse'))
        .to eq([star, { 'hooks' => [ours_line] }])
    end

    it 'takes only ours on off and keeps the star group' do
      settings('hooks' => { 'PreToolUse' => [star] })
      sut.run(%w[on])
      sut.run(%w[off])
      expect(read_settings.dig('hooks', 'PreToolUse')).to eq([star])
    end

    it 'says on already with a star group on the current path' do
      sut.run(%w[on])
      data = read_settings
      data['hooks']['PreToolUse'] =
        [{ 'matcher' => '*', 'hooks' => [ours_line] }]
      settings(data)
      expect { sut.run(%w[on]) }.to output("hooks are on already\n").to_stdout
    end

    it 'changes no byte with a star group on the current path' do
      sut.run(%w[on])
      data = read_settings
      data['hooks']['PreToolUse'] =
        [{ 'matcher' => '*', 'hooks' => [ours_line] }]
      settings(data)
      before = File.read(path)
      sut.run(%w[on])
      expect(File.read(path)).to eq(before)
    end
  end

  describe 'the record' do
    let(:record_path) { File.join(@dir, 'dude', 'settings.json') }
    let(:recorded) { JSON.parse(File.read(record_path))['hooks'] }

    it 'gets the three lines it added' do
      sut.run(%w[on])
      expect(recorded.map { _1['event'] })
        .to eq(%w[PreToolUse PreCompact SessionStart])
    end

    it 'gets each line with its event, matcher and command' do
      sut.run(%w[on])
      expect(recorded).to eq(
        [
          { 'event' => 'PreToolUse', 'command' => "#{bin} minion" },
          { 'event' => 'PreCompact', 'command' => "#{bin} recap" },
          {
            'event' => 'SessionStart',
            'matcher' => 'compact',
            'command' => "#{bin} recap"
          }
        ]
      )
    end

    it 'gets the line of a dude path that it aims again' do
      settings(
        'hooks' => {
          'PreToolUse' => [
            {
              'matcher' => 'Bash|Edit|Write',
              'hooks' => [
                {
                  'type' => 'command',
                  'command' => '/old/bin/dude minion dude'
                }
              ]
            }
          ]
        }
      )
      sut.run(%w[on])
      expect(recorded.first).to eq(
        'event' => 'PreToolUse',
        'command' => "#{bin} minion"
      )
    end

    it 'keeps the old record when the settings are not valid JSON' do
      File.write(path, '{ "theme": ')
      record.add_hooks(
        {},
        'hooks' => { 'PreCompact' => [{ 'hooks' => [recap] }] }
      )
      before = File.read(record_path)
      expect { sut.run(%w[on]) }.to raise_error(SystemExit)
      expect(File.read(record_path)).to eq(before)
    end

    it 'gets no line of the user' do
      settings('hooks' => { 'PreCompact' => [{ 'hooks' => [mine] }] })
      sut.run(%w[on])
      expect(recorded.map { _1['command'] })
        .to eq(["#{bin} recap", "#{bin} minion", "#{bin} recap"])
    end

    it 'is gone on off' do
      sut.run(%w[on])
      sut.run(%w[off])
      expect(File.exist?(record_path)).to be(false)
    end

    it 'is gone on off already' do
      settings('theme' => 'dark')
      record.add_hooks(
        {},
        'hooks' => { 'PreCompact' => [{ 'hooks' => [recap] }] }
      )
      sut.run(%w[off])
      expect(File.exist?(record_path)).to be(false)
    end

    it 'is not touched on on already' do
      sut.run(%w[on])
      before = File.read(record_path)
      sut.run(%w[on])
      expect(File.read(record_path)).to eq(before)
    end

    it 'is not written when the settings are not valid JSON' do
      File.write(path, '{ "theme": ')
      expect { sut.run(%w[on]) }.to raise_error(SystemExit)
      expect(File.exist?(record_path)).to be(false)
    end
  end

  context 'with a null where the groups go' do
    it 'puts our recap in when PreCompact is null' do
      settings('hooks' => { 'PreCompact' => nil })
      sut.run(%w[on])
      expect(read_settings.dig('hooks', 'PreCompact'))
        .to eq([{ 'hooks' => [ours_recap] }])
    end

    it 'puts our recap in when SessionStart is null' do
      settings('hooks' => { 'SessionStart' => nil })
      sut.run(%w[on])
      expect(read_settings.dig('hooks', 'SessionStart')).to eq(
        [{ 'matcher' => 'compact', 'hooks' => [ours_recap] }]
      )
    end

    it 'puts the three hooks in when hooks is null' do
      settings('hooks' => nil)
      expect { sut.run(%w[on]) }.to output("hooks are on\n").to_stdout
      expect(Dude::Settings::SettingsRecord.hook_lines(read_settings).size)
        .to eq(3)
    end

    it 'says off already when PreCompact is null' do
      data = { 'hooks' => { 'PreCompact' => nil } }
      settings(data)
      File.utime(Time.at(0), Time.at(0), path)
      expect { sut.run(%w[off]) }.to output("hooks are off already\n").to_stdout
      expect(File.read(path)).to eq(JSON.generate(data))
      expect(File.mtime(path)).to eq(Time.at(0))
    end

    it 'says off already when hooks is null' do
      data = { 'hooks' => nil }
      settings(data)
      File.utime(Time.at(0), Time.at(0), path)
      expect { sut.run(%w[off]) }.to output("hooks are off already\n").to_stdout
      expect(File.read(path)).to eq(JSON.generate(data))
      expect(File.mtime(path)).to eq(Time.at(0))
    end
  end

  context 'with a user line that is dude minion other in our group' do
    let(:line) { { 'type' => 'command', 'command' => 'dude minion other' } }
    let(:group) { { 'matcher' => 'Bash|Edit|Write', 'hooks' => [line] } }

    it 'keeps the user line on on and on off' do
      settings('hooks' => { 'PreToolUse' => [group] })
      sut.run(%w[on])
      expect(read_settings.dig('hooks', 'PreToolUse').first).to eq(group)
      sut.run(%w[off])
      expect(read_settings.dig('hooks', 'PreToolUse')).to eq([group])
    end
  end

  describe '#on?' do
    let(:record_path) { File.join(@dir, 'dude', 'settings.json') }

    it 'is false with no settings file and makes no file' do
      expect(sut.on?).to be(false)
      expect(File.exist?(path)).to be(false)
      expect(File.exist?(record_path)).to be(false)
    end

    it 'is true once the hooks are on and changes no byte' do
      sut.run(%w[on])
      before = File.read(path)
      expect(sut.on?).to be(true)
      expect(File.read(path)).to eq(before)
    end

    it 'is false with the hooks off and changes no byte' do
      settings('theme' => 'dark')
      expect(sut.on?).to be(false)
      expect(read_settings).to eq('theme' => 'dark')
    end

    it 'aborts and changes no byte when settings are not valid JSON' do
      File.write(path, '{ nope')
      expect { sut.on? }
        .to raise_error(SystemExit, 'settings.json is not valid JSON')
      expect(File.read(path)).to eq('{ nope')
    end

    it 'aborts when settings are not an object' do
      File.write(path, '[1]')
      expect { sut.on? }
        .to raise_error(SystemExit, 'settings.json is not valid JSON')
      expect(File.read(path)).to eq('[1]')
    end
  end
end
