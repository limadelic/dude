require 'json'
require 'open3'
require 'timeout'

WINDOW_VAR = 'CLAUDE_CODE_AUTO_COMPACT_WINDOW'
NOISE =
  /^(?:\S*: warning: .*|not interactive and .*|compinit: .*)\n/

Before('@bar_print') { @real_window = ENV.delete(WINDOW_VAR) }
After('@bar_print') { ENV[WINDOW_VAR] = @real_window if @real_window }

Given('the status line has a compact window of {int}') do |window|
  @status_window = window.to_s
end

When('the status line of {word} runs') do |name|
  status_run(name, 40, 'status_line')
end

When('the status line of {word} runs with {int}% context') do |name, pct|
  status_run(name, pct, 'status_line')
end

When('the old status line of {word} runs') do |name|
  status_run(name, 40, 'status_line')
end

When('the bar runs with an open pipe that sends nothing') do
  env = { 'HOME' => @home, 'CLAUDE_CODE_SESSION_ID' => @session_id }
  Open3.popen3(env, 'zsh', '-lic', 'dude bar') do |stdin, out, _err, wait|
    @output = Timeout.timeout(20) { out.read }
    stdin.close
    @status = wait.value.exitstatus
  end
end

Then('the output is the status line of {word}') do |name|
  raise "Expected #{@lines[name].inspect}, got #{bar_out.inspect}" unless
    bar_out == @lines[name]
end

Then('the output is one line with {string}') do |text|
  raise "Expected one line with '#{text}', got:\n#{bar_plain}" unless
    bar_plain.lines.size == 1 && bar_plain.include?(text)
end

Then('the output has {string}') do |text|
  raise "Expected '#{text}' in:\n#{bar_plain}" unless bar_plain.include?(text)
end

Then('the output has no {string}') do |text|
  raise "Found '#{text}' in:\n#{bar_plain}" if bar_plain.include?(text)
end

Given('the status file is remembered') do
  @status_saved = status_bytes
end

Then('the status file is unchanged') do
  raise 'status.json changed' unless status_bytes == @status_saved
end

def bar_out = @output.gsub(NOISE, '')

def bar_plain = bar_out.gsub(DudeGrammar::ANSI, '')

def status_run(name, pct, command)
  env = { 'HOME' => @home, WINDOW_VAR => @status_window }
  out, err, status = Open3.capture3(
    env, 'zsh', '-lic', "dude #{command}", stdin_data: bar_json(name, pct)
  )
  raise "status line failed: #{err}" unless status.success?

  @lines = (@lines || {}).merge(name => out)
  @status_window = nil
end

def bar_json(name, pct)
  JSON.generate(
    session_id: session_id_of(name),
    context_window: { used_percentage: pct, total_input_tokens: 100_000 },
    rate_limits: {},
    transcript_path: @session_log
  )
end

def status_path = File.join(@home, '.claude', 'status.json')

def status_bytes = File.exist?(status_path) ? File.binread(status_path) : nil
