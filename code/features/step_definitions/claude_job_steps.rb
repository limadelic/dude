def claude_job(id, name, session, live)
  pid = 5099 if live
  state = live ? 'idle' : 'stopped'
  {
    'id' => id, 'name' => name, 'sessionId' => session,
    'state' => state, 'pid' => pid, 'cwd' => @home
  }
end

def put_claude_job(file, row, keep)
  path = File.join(@bin, file)
  rows = JSON.parse(File.read(path)).reject { |job| job['id'] == row['id'] }
  File.write(path, JSON.generate(keep ? [*rows, row] : rows))
end

Given(
  /^the claude job "([^"]+)" named "([^"]+)" with session "([^"]+)" is (\w+)$/
) do |id, name, session, state|
  live = state == 'live'
  row = claude_job(id, name, session, live)
  put_claude_job('all.json', row, true)
  put_claude_job('live.json', row, live)
end
