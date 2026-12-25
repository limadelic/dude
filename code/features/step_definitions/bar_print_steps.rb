require 'json'
require 'open3'
require 'timeout'

WINDOW_VAR = 'CLAUDE_CODE_AUTO_COMPACT_WINDOW'
NOISE =
  /^(?:\S*: warning: .*|not interactive and .*|compinit: .*)\n/

Before('@bar_print') { @real_window = ENV.delete(WINDOW_VAR) }
After('@bar_print') { ENV[WINDOW_VAR] = @real_window if @real_window }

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
