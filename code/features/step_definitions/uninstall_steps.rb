require 'bundler'
require 'fileutils'
require 'json'
require 'open3'
require 'tmpdir'
require_relative '../support/gem_sandbox'
require_relative '../../lib/dude/status_line/bar_snapshot'

module UninstallSteps
  CODE = File.expand_path('../..', __dir__)
  STATE = %w[
    dude/bar.json dude/settings.json dude/usage_cache.json
    .spend-cache.json status.json
  ].freeze
  RESTART = 'dude/restart'
  DUDE_TEXT = {
    'status.json' => '{"base":{"s1":"x"},"days_left":3}',
    '.spend-cache.json' => '{"updated_at":"2026-01-01","spend":1.5,"limit":10}'
  }.freeze
  USER_FILES = {
    'skills/mine/SKILL.md' => "# mine\n",
    'agents/mine.md' => "# mine agent\n",
    'hooks/mine.sh' => "#!/bin/sh\necho mine\n",
    'shell.zshrc' => "export MINE=1\n"
  }.freeze

  def sandbox_home = File.join(@root, 'home')

  def claude_file(rel) = File.join(sandbox_home, '.claude', rel)

  def sandbox_gems = File.join(@root, 'gems')

  def sandbox_bin = File.join(sandbox_gems, 'bin')

  def sandbox_env
    {
      'HOME' => sandbox_home, 'GEM_HOME' => sandbox_gems,
      'GEM_PATH' => sandbox_gems,
      'TMPDIR' => File.join(@root, 'tmp'),
      'PATH' => "#{File.join(@root, 'stubs')}:#{ENV['PATH']}",
      'LANG' => 'en_US.UTF-8', 'LC_ALL' => 'en_US.UTF-8',
      'CLAUDE_CODE_SESSION_ID' => nil
    }
  end

  def run_gem(*args, chdir: @root)
    env = sandbox_env
    GemSandbox.check!(env, @root) if %w[install uninstall].include?(args.first)
    record_result(*capture_unbundled(env, 'gem', *args, chdir: chdir))
  end

  def capture_unbundled(env, *cmd, chdir: @root)
    Bundler.with_unbundled_env { Open3.capture3(env, *cmd, chdir: chdir) }
  end

  def run_dude(*args)
    env = sandbox_env.merge(
      'RUBYOPT' => nil, 'BUNDLE_GEMFILE' => nil, 'RUBYLIB' => @deps
    )
    out, err, status = Open3.capture3(
      env, dude_exe, *args, chdir: sandbox_home
    )
    record_result(out, err, status)
    raise "dude #{args.join(' ')} failed:\n#{err}" unless @status.zero?
  end

  def record_result(out, err, status)
    @out = out
    @err = err
    @status = status.exitstatus
  end

  def dude_exe = File.join(sandbox_gems, 'gems', 'duder-0.2.6', 'bin', 'dude')

  def build_gem(version)
    dir = stage_gem(version)
    file = File.join(@root, "duder-#{version}.gem")
    run_gem('build', 'duder.gemspec', '-o', file, chdir: dir)
    raise @err unless @status.zero?

    file
  end

  def stage_gem(version)
    dir = File.join(@root, "src-#{version}")
    FileUtils.mkdir_p(dir)
    FileUtils.cp_r(%w[lib bin].map { File.join(CODE, _1) }, dir, preserve: true)
    write_gemspec(dir, version)
    dir
  end

  def write_gemspec(dir, version)
    spec = File.read(File.join(CODE, 'duder.gemspec'))
    File.write(
      File.join(dir, 'duder.gemspec'),
      spec.sub("'0.2.6'", "'#{version}'")
    )
  end

  def install_gem(version)
    run_gem(
      'install', '--local', '--ignore-dependencies', '--no-document',
      '--install-dir', sandbox_gems, '--bindir', sandbox_bin,
      build_gem(version)
    )
    raise @err unless @status.zero?
  end

  def write_claude_file(rel, text)
    FileUtils.mkdir_p(File.dirname(claude_file(rel)))
    File.write(claude_file(rel), text)
  end

  def write_settings_file(text)
    write_claude_file('settings.json', text)
    @settings_before = text
  end

  def snapshot_home
    Dir.glob(File.join(sandbox_home, '**', '*'), File::FNM_DOTMATCH)
      .select { File.file?(_1) }
      .to_h { [_1.delete_prefix("#{sandbox_home}/"), File.binread(_1)] }
  end

  def stayed_line
    @out.lines.map(&:strip).find { _1.start_with?('Stayed:') }.to_s
  end
end

World(UninstallSteps)

Before('@uninstall') do
  @root = File.realpath(Dir.mktmpdir('dude_uninstall_feature'))
  @deps = %w[thor cronex].flat_map do |name|
    Gem::Specification.find_by_name(name).full_require_paths
  end.join(':')
  %w[home gems tmp stubs].each { FileUtils.mkdir_p(File.join(@root, _1)) }
  %w[claude azor].each do |name|
    path = File.join(@root, 'stubs', name)
    File.write(path, "#!/bin/sh\nexit 1\n")
    File.chmod(0o755, path)
  end
end

After('@uninstall') do
  %w[dude silos].each do |rel|
    dir = claude_file(rel)
    File.chmod(0o755, dir) if File.directory?(dir)
  end
end

Given('the dude off folder of job j1 has notes.txt') do
  write_claude_file('dude/off/j1/notes.txt', "mine\n")
end

Then('the sample dude off folder of job j1 is still there') do
  notes = claude_file('dude/off/j1/notes.txt')
  raise 'dude/off/j1/notes.txt is gone' unless File.file?(notes)
end

Then(/^the stayed line does not include "(.+)"$/) do |text|
  raise "Expected no '#{text}' in: #{@out}" if stayed_line.include?(text)
end

Given("a sample home with the user's own files") do
  UninstallSteps::USER_FILES.each { |rel, text| write_claude_file(rel, text) }
  @keep = UninstallSteps::USER_FILES.keys.to_h do |rel|
    [rel, File.binread(claude_file(rel))]
  end
  write_settings_file(
    JSON.pretty_generate(
      'hooks' => {
        'PreToolUse' => [
          {
            'matcher' => 'Bash', 'hooks' => [
              { 'type' => 'command', 'command' => '~/.claude/hooks/mine.sh' }
            ]
          }
        ]
      },
      'statusLine' => { 'type' => 'command', 'command' => '~/mine_line.sh' }
    ) + "\n"
  )
end

Given('the sample settings.json is:') do |text|
  write_settings_file("#{text}\n")
end

Given('the sample settings.json is not valid JSON') do
  write_settings_file("{ nope\n")
end

Given('the sample settings.json has a dude status line with no record') do
  write_settings_file(
    JSON.pretty_generate(
      'theme' => 'dark',
      'statusLine' => {
        'type' => 'command', 'command' => '/x/bin/dude status_line',
        'padding' => 0
      }
    ) + "\n"
  )
end

Given('dude is installed') do
  install_gem('0.2.6')
end

Given('dude is also installed at 0.2.7') do
  install_gem('0.2.7')
end

Given('the dude state files are there') do
  (UninstallSteps::STATE + [UninstallSteps::RESTART]).each do |rel|
    text = UninstallSteps::DUDE_TEXT.fetch(rel, "#{rel}\n")
    write_claude_file(rel, text) unless File.exist?(claude_file(rel))
  end
end

Given('the sample status.json is the reader\'s own') do
  write_claude_file('status.json', "{\"mine\":1}\n")
end

Given('the sample home is a git repo tracking status.json') do
  repo = claude_file('')
  Open3.capture3(sandbox_env, 'git', '-C', repo, 'init', '-q')
  Open3.capture3(sandbox_env, 'git', '-C', repo, 'add', 'status.json')
end

Given('the sample dude folder is not writable') do
  File.chmod(0o555, claude_file('dude'))
end

When(/^dude (.+) runs$/) do |words|
  run_dude(*words.split)
end

When('gem uninstall runs') do
  @before = File.read(claude_file('settings.json'))
  run_gem('uninstall', 'duder', '-x', '--bindir', sandbox_bin)
end

When('the gem uninstall of 0.2.7 runs') do
  @snapshot = snapshot_home
  run_gem('uninstall', 'duder', '-x', '-v', '0.2.7', '--bindir', sandbox_bin)
end

Then(/^the gem exits (\d+)$/) do |code|
  unless @status == code.to_i
    raise "Expected exit #{code}, got #{@status}:\n#{@err}"
  end
end

Then("the user's own files are the same") do
  @keep.each do |rel, bytes|
    raise "#{rel} changed" unless File.binread(claude_file(rel)) == bytes
  end
end

Then('the sample settings.json is as it was') do
  now = File.read(claude_file('settings.json'))
  raise 'settings.json changed' unless now == @settings_before
end

Then('the sample home is as it was') do
  raise 'the sample home changed' unless snapshot_home == @snapshot
end

Then('the dude state files are in the printed folder') do
  folder = @out[/went to (\S+)/, 1] or raise "no folder printed in:\n#{@out}"
  UninstallSteps::STATE.each do |rel|
    raise "#{rel} is not in #{folder}" unless File.file?(File.join(folder, rel))
    raise "#{rel} is still in the home" if File.exist?(claude_file(rel))
  end
end

Then('the dude restart file stays') do
  raise 'restart is gone' unless File.file?(claude_file(UninstallSteps::RESTART))
end

Then(/^the stayed line includes "(.+)"$/) do |text|
  raise "Expected '#{text}' in: #{@out}" unless stayed_line.include?(text)
end

Then(/^the error output has one line starting with "(.+)"$/) do |text|
  lines = @err.lines
  raise "Expected one error line, got:\n#{@err}" unless lines.size == 1
  raise "Expected '#{text}' in: #{@err}" unless lines.first.start_with?(text)
end

Then('the sample status.json stays') do
  raise 'status.json is gone' unless File.file?(claude_file('status.json'))
end

Given(/^the dude hook entry gets a timeout of 5$/) do
  path = claude_file('settings.json')
  data = JSON.parse(File.read(path))
  data.fetch('hooks', {}).each_value do |groups|
    groups.each do |group|
      group['hooks'].each do |entry|
        entry['timeout'] = 5 if entry['command'].to_s.include?('dude')
      end
    end
  end
  File.write(path, JSON.pretty_generate(data) + "\n")
end

Then(/^the settings\.json still has a dude hook with a timeout of 5$/) do
  data = JSON.parse(File.read(claude_file('settings.json')))
  entries = data.fetch('hooks', {}).values.flatten.flat_map { _1['hooks'] }
  raise "no timed dude hook in #{data}" unless entries.any? {
    _1['timeout'] == 5
  }
end

Given(/^the sample settings\.json\.bak holds "(.+)"$/) do |text|
  File.write(claude_file('settings.json.bak'), text)
end

Then(/^the sample settings\.json\.bak still holds "(.+)"$/) do |text|
  now = File.read(claude_file('settings.json.bak'))
  raise "settings.json.bak changed to #{now}" unless now == text
end

Then('the settings.json copy is in the printed folder') do
  folder = @out[/went to (\S+)/, 1] or raise "no folder printed in:\n#{@out}"
  copy = File.join(folder, 'settings.json')
  raise "no copy at #{copy}" unless File.file?(copy)

  same = File.read(copy) == @before
  raise 'the copy is not the settings from before' unless same
end

Given('the sample settings.json is read-only') do
  File.chmod(0o444, claude_file('settings.json'))
end

Then('the settings.json is as the uninstall found it') do
  now = File.read(claude_file('settings.json'))
  raise 'settings.json changed' unless now == @before
end

Given('git cannot run') do
  git = File.join(@root, 'stubs', 'git')
  File.write(git, "#!/nowhere\n")
  File.chmod(0o755, git)
end

Then('the output says nothing of dude stayed') do
  nothing = 'Nothing of dude stayed'
  raise "Expected #{nothing} in: #{@out}" unless @out.include?(nothing)
end

Given('the user has notes and off files in the dude folder') do
  write_claude_file('dude/notes.txt', "mine\n")
  write_claude_file('dude/off.json', "{}\n")
end

Then('the dude settings record stays') do
  record = claude_file('dude/settings.json')
  raise 'dude/settings.json is gone' unless File.file?(record)
end

Then('the output does not say nothing of dude stayed') do
  nothing = 'Nothing of dude stayed'
  raise "Expected something named in: #{@out}" if @out.include?(nothing)
end

Given('dude has bar files of two sessions') do
  bars = claude_file('dude/bars')
  %w[bar-one bar-two].each do |id|
    session = { 'session_id' => id }
    Dude::StatusLine::BarSnapshot.save(session, '{}', nil, {}, bars)
  end
end

Given('the dude bars folder cannot be read') do
  File.chmod(0o000, claude_file('dude/bars'))
end

Given('the reader has a bar file in dude bars') do
  write_claude_file('dude/bars/mine.json', "{\"mine\":1}\n")
end

Then('the dude bar files are in the printed folder') do
  folder = @out[/went to (\S+)/, 1] or raise "no folder printed in:\n#{@out}"
  %w[bar-one bar-two].each do |id|
    rel = "dude/bars/#{id}.json"
    raise "#{rel} is not in #{folder}" unless File.file?(File.join(folder, rel))
    raise "#{rel} is still in the home" if File.exist?(claude_file(rel))
  end
end
