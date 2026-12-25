require 'json'
require 'open3'
require 'bundler'
require_relative '../support/gem_sandbox'
require_relative '../support/round_trip_terminal'
require_relative '../support/round_trip_hooks'
require_relative '../support/round_trip_stand_in'

module RoundTripSteps
  include RoundTripTerminal

  DONNY_ID = 'd0c0ffee'.freeze
  UNINSTALL_FOLDER = %r{\S*/dude_uninstall\d+-\d+-\w+}
  COLOUR = /\e\[[\d;]*m/

  def trip_folder = File.join(sandbox_home, 'project')

  def trip_local
    File.join(trip_folder, '.claude', 'dudes', 'dude', 'CLAUDE.local.md')
  end

  def trip_jobs = File.join(sandbox_home, '.claude', 'jobs')

  def trip_rows
    Dir.glob(File.join(trip_jobs, '*', 'state.json'))
      .map { JSON.parse(File.read(_1)) }
  end

  def trip_session(name)
    trip_rows.find { _1['name'] == name }&.fetch('sessionId')
  end

  def trip_eli_path
    Gem::Specification.find_by_name('elint').full_require_paths.join(':')
  end

  def trip_env(session = nil)
    sandbox_env.merge(
      'RUBYOPT' => nil, 'BUNDLE_GEMFILE' => nil,
      'RUBYLIB' => [@deps, trip_eli_path].join(':'),
      'CLAUDE_CODE_SESSION_ID' => session, 'SSH_CONNECTION' => nil
    )
  end

  def trip_dude(words, session: nil)
    out, err, status = Open3.capture3(
      trip_env(session), dude_exe, *words.split, chdir: trip_folder
    )
    record_result(out, err, status)
  end

  def trip_shown(text) = text.gsub(sandbox_home, '~')

  def trip_output_is(text)
    actual = trip_shown(@out)
    raise "Expected:\n#{text}\ngot:\n#{actual}\nerr:\n#{@err}" unless
      actual == "#{text}\n"
  end

  def trip_write_claude
    path = File.join(@root, 'stubs', 'claude')
    File.write(path, RoundTripStandIn.script)
    File.chmod(0o755, path)
  end

  def trip_seed_donny
    row = {
      'id' => DONNY_ID, 'name' => 'donny', 'state' => 'working',
      'status' => 'idle', 'cwd' => trip_folder,
      'sessionId' => "#{DONNY_ID}-0000-4000-8000-000000000000"
    }
    trip_save_job(row)
    trip_touch_transcript(row['sessionId'])
  end

  def trip_save_job(row)
    dir = File.join(trip_jobs, row['id'])
    FileUtils.mkdir_p(dir)
    File.write(File.join(dir, 'state.json'), JSON.generate(row))
  end

  def trip_touch_transcript(session)
    dir = File.join(sandbox_home, '.claude', 'projects', 'by-hand')
    FileUtils.mkdir_p(dir)
    FileUtils.touch(File.join(dir, "#{session}.jsonl"))
  end

  def trip_bar_json
    JSON.generate(
      'session_id' => trip_session('dude'), 'cwd' => trip_folder,
      'context_window' => {
        'used_percentage' => 40,
        'total_input_tokens' => 100_000
      },
      'rate_limits' => {}
    )
  end

  def trip_draw_bar
    out, err, status = Open3.capture3(
      trip_env, dude_exe, 'status_line',
      stdin_data: trip_bar_json, chdir: trip_folder
    )
    raise "status line failed: #{err}" unless status.success?

    out
  end

  def trip_settings = File.read(claude_file('settings.json'))

  def trip_riley = File.read(trip_local)

  def trip_global = claude_file('CLAUDE.md')
end

World(RoundTripSteps)
World(RoundTripHooks)

Given('a project folder') do
  FileUtils.mkdir_p(trip_folder)
end

Given('the stand-in claude') do
  trip_write_claude
end

Given('donny was made by hand') do
  trip_seed_donny
end

Given('the global CLAUDE.md is:') do |text|
  FileUtils.mkdir_p(File.dirname(trip_global))
  File.write(trip_global, "#{text}\n")
end

Given('the editor changes {string} to {string} in the global') do |from, to|
  text = File.read(trip_global)
  raise "no #{from} in the global" unless text.include?(from)

  File.write(trip_global, text.sub(from, to))
end

Given('the editor adds the line {string} to the global') do |line|
  File.write(trip_global, "#{File.read(trip_global)}#{line}\n")
end

Given('the dude writes {string} under {word} in the local') do |line, section|
  File.write(trip_local, "#{trip_riley}\n## #{section}\n\n#{line}\n")
end

When('the gem install runs') do
  install_gem('0.2.6')
end

When('the shell runs these in order, each prints') do |table|
  table.raw.each do |command, text|
    trip_dude(command.delete_prefix('dude '))
    raise "exit #{@status} for #{command}:\n#{@err}" unless @status.zero?

    trip_output_is(text)
  end
end

When(/^the shell runs dude (.+)$/) do |words|
  trip_dude(words)
end

When(/^the session runs dude (.+)$/) do |words|
  trip_dude(words, session: trip_session('dude'))
end

When('the session of dude draws its bar') do
  @trip_bar = trip_draw_bar
end

When('the session compacts after the human typed') do |table|
  trip_compact(table.raw.flatten)
end

When('the {string} of dude uses the tool {word}') do |who, tool|
  agent = who == 'minion' ? { 'agent_id' => 'a1' } : {}
  call = { 'tool_name' => tool, 'tool_input' => {} }
  trip_hook('PreToolUse', call.merge(agent))
end

When('the dude moves New into Todo in his local') do
  call = { 'file_path' => trip_local }
  trip_hook('PreToolUse', 'tool_name' => 'Edit', 'tool_input' => call)
  raise "hook said: #{@out}#{@err}" unless @out.empty? && @status.zero?

  trip_merge_new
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
  trip_uninstall_on_terminal
end

Then('the {word} prints the line {string}') do |_who, text|
  lines = @out.lines.map(&:strip)
  raise "Expected line '#{text}' in:\n#{@out}" unless lines.include?(text)
end

Then('the output is:') do |text|
  trip_output_is(text)
end

Then('the listing without colours is:') do |text|
  actual = @out.gsub(RoundTripSteps::COLOUR, '')
  raise "Expected:\n#{text}\ngot:\n#{actual}" unless actual == "#{text}\n"
end

Then('the name {string} is struck through') do |name|
  raise "no struck #{name} in:\n#{@out}" unless
    @out.include?("\e[9m#{name}\e[0m")
end

Then('the uninstall prints:') do |text|
  actual = trip_shown(@out)
    .gsub(RoundTripSteps::UNINSTALL_FOLDER, '/.../dude_uninstall<id>')
  raise "Expected:\n#{text}\ngot:\n#{actual}\nerr:\n#{@err}" unless
    actual == "#{text}\n"
end

Then('the command prints nothing') do
  raise "Expected no output, got:\n#{@out}" unless @out.empty?
end

Then('the output is the bar the session drew') do
  raise "Expected #{@trip_bar.inspect}, got #{@out.inspect}" unless
    @out == @trip_bar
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
  raise "dude left in settings.json:\n#{trip_settings}" if
    trip_settings.include?('dude')
end

Then('donny is still there') do
  row = trip_rows.find { _1['name'] == 'donny' }
  raise 'donny is gone' unless row && !row['removed']
end

Then('the riley is still in the local') do
  raise 'the riley is gone' unless
    trip_riley.include?('- riley: find the rug')
end
