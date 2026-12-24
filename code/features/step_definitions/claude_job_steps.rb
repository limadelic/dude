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

Given(
  /^the claude job "([^"]+)" runs in the folder "([^"]+)"$/
) do |id, folder|
  %w[all.json live.json].each do |file|
    path = File.join(@bin, file)
    rows = JSON.parse(File.read(path)).map do |job|
      job['id'] == id ? job.merge('cwd' => folder) : job
    end
    File.write(path, JSON.generate(rows))
  end
end

Given(
  /^the parked silo "([^"]+)" in folder "([^"]+)" with id "([^"]+)"$/
) do |name, folder, id|
  path = File.join(@home, '.claude', 'dude', 'off.json')
  FileUtils.mkdir_p(File.dirname(path))
  File.write(path, JSON.generate(name => { 'id' => id, 'cwd' => folder }))
end

Then(/^the off\.json has the silo "([^"]+)"$/) do |name|
  path = File.join(@home, '.claude', 'dude', 'off.json')
  raise "no #{name} in off.json" unless JSON.parse(File.read(path)).key?(name)
end

Then(/^the off\.json has no silo "([^"]+)"$/) do |name|
  path = File.join(@home, '.claude', 'dude', 'off.json')
  rows = File.exist?(path) ? JSON.parse(File.read(path)) : {}
  raise "#{name} is in off.json" if rows.key?(name)
end

Given(/^the claude launches do not come up$/) do
  write_bin('bg.sh', bg_stub_silent, 0o755)
end

Given(/^the transcript of session "([^"]+)" exists$/) do |id|
  touch_transcript(id)
end
