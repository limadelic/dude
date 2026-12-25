def session_log_file
  @session_log ||= File.join(@home || ENV.fetch('HOME'), 'session.jsonl')
end

def append_session_log(line)
  File.write(session_log_file, "#{JSON.generate(line)}\n", mode: 'a')
end

Given('the session log has a request of {int} tokens') do |tokens|
  append_session_log(usage_line(tokens, false))
end

def usage_line(tokens, sidechain)
  usage = { input_tokens: tokens, cache_read_input_tokens: 0 }
  { type: 'assistant', isSidechain: sidechain, message: { usage: usage } }
end
