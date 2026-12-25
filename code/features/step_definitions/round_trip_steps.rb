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

Given('the stand-in claude') do
  trip_write_claude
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

Then('the output is:') do |text|
  trip_output_is(text)
end
