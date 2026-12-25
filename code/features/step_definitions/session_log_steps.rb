def session_log_file
  @session_log ||= File.join(@home || ENV.fetch('HOME'), 'session.jsonl')
end

def append_session_log(line)
  File.write(session_log_file, "#{JSON.generate(line)}\n", mode: 'a')
end

Given('the session log has a request of {int} tokens') do |tokens|
  append_session_log(usage_line(tokens, false))
end

Given('the session log has a sidechain request of {int} tokens') do |tokens|
  append_session_log(usage_line(tokens, true))
end

Given('the session log has a compact') do
  append_session_log(type: 'system', subtype: 'compact_boundary')
end

def usage_line(tokens, sidechain)
  usage = { input_tokens: tokens, cache_read_input_tokens: 0 }
  { type: 'assistant', isSidechain: sidechain, message: { usage: usage } }
end

Given('the session has a context window of {int} tokens') do |size|
  @session_tokens = (@session_tokens || {}).merge(context_window_size: size)
end

Given('the session is at {int} input tokens') do |tokens|
  @session_tokens = (@session_tokens || {}).merge(total_input_tokens: tokens)
end

When('the status file is broken') do
  File.write(status_file_path, '{not json')
end

When('the status file is missing') do
  File.delete(status_file_path) if File.exist?(status_file_path)
end

def status_file_path
  Dude::StatusLine::StatusFile.path(Dude::StatusLine::StatusFile.home)
end

Given('the first request in the session log is {int} tokens') do |tokens|
  text = File.read(session_log_file)
  old = text[/"input_tokens":\d+/]
  replacement = "\"input_tokens\":#{tokens}"
  raise "length differs: #{old}" unless old.size == replacement.size

  File.write(session_log_file, text.sub(old, replacement))
end

Given('the session log has a half request of {int} tokens') do |tokens|
  @half_line = JSON.generate(usage_line(tokens, false))
  File.write(session_log_file, @half_line[0...(@half_line.size / 2)], mode: 'a')
end

Given('the half request is completed') do
  rest = @half_line[(@half_line.size / 2)..]
  File.write(session_log_file, "#{rest}\n", mode: 'a')
end
