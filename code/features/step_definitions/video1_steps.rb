require 'json'
require 'open3'
require 'bundler'
require_relative '../support/gem_sandbox'
require_relative '../support/video1_terminal'
require_relative '../support/video1_hooks'
require_relative '../support/video1_stand_in'

module Video1Steps
  include Video1Terminal

  DONNY_ID = 'd0c0ffee'.freeze
  UNINSTALL_FOLDER = %r{\S*/dude_uninstall\d+-\d+-\w+}
  COLOUR = /\e\[[\d;]*m/

  def video1_folder = File.join(sandbox_home, 'project')

  def video1_local
    File.join(video1_folder, '.claude', 'dudes', 'dude', 'CLAUDE.local.md')
  end

  def video1_jobs = File.join(sandbox_home, '.claude', 'jobs')

  def video1_rows
    Dir.glob(File.join(video1_jobs, '*', 'state.json'))
      .map { JSON.parse(File.read(_1)) }
  end

  def video1_session(name)
    video1_rows.find { _1['name'] == name }&.fetch('sessionId')
  end

  def video1_eli_path
    Gem::Specification.find_by_name('elint').full_require_paths.join(':')
  end

  def video1_env(session = nil)
    sandbox_env.merge(
      'RUBYOPT' => nil, 'BUNDLE_GEMFILE' => nil,
      'RUBYLIB' => [@deps, video1_eli_path].join(':'),
      'CLAUDE_CODE_SESSION_ID' => session, 'SSH_CONNECTION' => nil
    )
  end

  def video1_dude(words, session: nil)
    out, err, status = Open3.capture3(
      video1_env(session), dude_exe, *words.split, chdir: video1_folder
    )
    record_result(out, err, status)
  end

  def video1_shown(text) = text.gsub(sandbox_home, '~')

  def video1_output_is(text)
    actual = video1_shown(@out)
    raise "Expected:\n#{text}\ngot:\n#{actual}\nerr:\n#{@err}" unless
      actual == "#{text}\n"
  end

  def video1_write_claude
    path = File.join(@root, 'stubs', 'claude')
    File.write(path, Video1StandIn.script)
    File.chmod(0o755, path)
  end

  def video1_seed_donny
    row = {
      'id' => DONNY_ID, 'name' => 'donny', 'state' => 'working',
      'status' => 'idle', 'cwd' => video1_folder,
      'sessionId' => "#{DONNY_ID}-0000-4000-8000-000000000000"
    }
    video1_save_job(row)
    video1_touch_transcript(row['sessionId'])
  end

  def video1_save_job(row)
    dir = File.join(video1_jobs, row['id'])
    FileUtils.mkdir_p(dir)
    File.write(File.join(dir, 'state.json'), JSON.generate(row))
  end

  def video1_touch_transcript(session)
    dir = File.join(sandbox_home, '.claude', 'projects', 'by-hand')
    FileUtils.mkdir_p(dir)
    FileUtils.touch(File.join(dir, "#{session}.jsonl"))
  end

  def video1_bar_json
    JSON.generate(
      'session_id' => video1_session('dude'), 'cwd' => video1_folder,
      'context_window' => {
        'used_percentage' => 40,
        'total_input_tokens' => 100_000
      },
      'rate_limits' => {}
    )
  end

  def video1_draw_bar
    out, err, status = Open3.capture3(
      video1_env, dude_exe, 'status_line',
      stdin_data: video1_bar_json, chdir: video1_folder
    )
    raise "status line failed: #{err}" unless status.success?

    out
  end

  def video1_settings = File.read(claude_file('settings.json'))

  def video1_riley = File.read(video1_local)

  def video1_global = claude_file('CLAUDE.md')
end

World(Video1Steps)
World(Video1Hooks)

Given('the video 1 project folder') do
  FileUtils.mkdir_p(video1_folder)
end

Given('the stand-in claude') do
  video1_write_claude
end

Given('donny was made by hand') do
  video1_seed_donny
end

Given('the global CLAUDE.md is:') do |text|
  FileUtils.mkdir_p(File.dirname(video1_global))
  File.write(video1_global, "#{text}\n")
end

Given('the editor changes {string} to {string} in the global') do |from, to|
  text = File.read(video1_global)
  raise "no #{from} in the global" unless text.include?(from)

  File.write(video1_global, text.sub(from, to))
end

Given('the editor adds the line {string} to the global') do |line|
  File.write(video1_global, "#{File.read(video1_global)}#{line}\n")
end

Given('the dude writes {string} under {word} in the local') do |line, section|
  File.write(video1_local, "#{video1_riley}\n## #{section}\n\n#{line}\n")
end

When('the gem install runs') do
  install_gem('0.2.6')
end

When('the shell runs these in order, each prints') do |table|
  table.raw.each do |command, text|
    video1_dude(command.delete_prefix('dude '))
    raise "exit #{@status} for #{command}:\n#{@err}" unless @status.zero?

    video1_output_is(text)
  end
end

When(/^the shell runs dude (.+)$/) do |words|
  video1_dude(words)
end

When(/^the session runs dude (.+)$/) do |words|
  video1_dude(words, session: video1_session('dude'))
end

When('the session of dude draws its bar') do
  @video1_bar = video1_draw_bar
end

When('the session compacts after the human typed') do |table|
  video1_compact(table.raw.flatten)
end

When('the {string} of dude uses the tool {word}') do |who, tool|
  agent = who == 'minion' ? { 'agent_id' => 'a1' } : {}
  call = { 'tool_name' => tool, 'tool_input' => {} }
  video1_hook('PreToolUse', call.merge(agent))
end

When('the dude moves New into Todo in his local') do
  call = { 'file_path' => video1_local }
  video1_hook('PreToolUse', 'tool_name' => 'Edit', 'tool_input' => call)
  raise "hook said: #{@out}#{@err}" unless @out.empty? && @status.zero?

  video1_merge_new
end

Then('the hook denies it with {string}') do |reason|
  answer = JSON.parse(@out)['hookSpecificOutput']
  got = answer.values_at('permissionDecision', 'permissionDecisionReason')
  raise "hook said: #{@out}" unless got == ['deny', reason]
end

Then('claude opened these views') do |table|
  views = File.readlines(File.join(sandbox_home, 'views'), chomp: true)
  raise "views were: #{views}" unless views == table.raw.flatten
end

When('the gem uninstall answers yes on a terminal') do
  video1_uninstall_on_terminal
end

Then('the {word} prints the line {string}') do |_who, text|
  lines = @out.lines.map(&:strip)
  raise "Expected line '#{text}' in:\n#{@out}" unless lines.include?(text)
end

Then('the output is:') do |text|
  video1_output_is(text)
end

Then('the listing without colours is:') do |text|
  actual = @out.gsub(Video1Steps::COLOUR, '')
  raise "Expected:\n#{text}\ngot:\n#{actual}" unless actual == "#{text}\n"
end

Then('the name {string} is struck through') do |name|
  raise "no struck #{name} in:\n#{@out}" unless
    @out.include?("\e[9m#{name}\e[0m")
end

Then('the uninstall prints:') do |text|
  actual = video1_shown(@out)
    .gsub(Video1Steps::UNINSTALL_FOLDER, '/.../dude_uninstall<id>')
  raise "Expected:\n#{text}\ngot:\n#{actual}\nerr:\n#{@err}" unless
    actual == "#{text}\n"
end

Then('the command prints nothing') do
  raise "Expected no output, got:\n#{@out}" unless @out.empty?
end

Then('the output is the bar the session drew') do
  raise "Expected #{@video1_bar.inspect}, got #{@out.inspect}" unless
    @out == @video1_bar
end

Then('the output is only the brain') do
  brain = @out.lines.size == 1 && @out.include?('🧠') &&
    !@out.include?('🌞') && !@out.include?('🌛')
  raise "Expected only the brain, got:\n#{@out}" unless brain
end

Then('the command exit code is {int}') do |code|
  raise "Expected exit #{code}, got #{@status}:\n#{@err}" unless
    @status == code
end

Then('the settings.json has no dude bar and no dude hook') do
  raise "dude left in settings.json:\n#{video1_settings}" if
    video1_settings.include?('dude')
end

Then('donny is still there') do
  row = video1_rows.find { _1['name'] == 'donny' }
  raise 'donny is gone' unless row && !row['removed']
end

Then('the riley is still in the local') do
  raise 'the riley is gone' unless
    video1_riley.include?('- riley: find the rug')
end
