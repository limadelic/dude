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

def edit_claude_job(id, changes)
  %w[all.json live.json].each do |file|
    edit_rows(File.join(@bin, file), id, changes)
  end
end

def edit_rows(path, id, changes)
  rows = JSON.parse(File.read(path))
  rows.each { |job| job.merge!(changes) if job['id'] == id }
  File.write(path, JSON.generate(rows))
end

Given(
  /^the claude job "([^"]+)" runs in the folder "([^"]+)"$/
) do |id, folder|
  edit_claude_job(id, 'cwd' => folder)
end

Given(/^the claude job "([^"]+)" is (busy|idle)$/) do |id, state|
  edit_claude_job(id, 'state' => state, 'status' => state)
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

Given(
  /^the job "([^"]+)" of session "([^"]+)" has these keys$/
) do |id, session, table|
  dir = File.join(@home, '.claude', 'jobs', id)
  FileUtils.mkdir_p(dir)
  state = { 'sessionId' => session, 'name' => 'otter' }
  table.hashes.each do |row|
    if row['key'] == 'order'
      File.write(File.join(dir, 'order'), row['value'])
    else
      state[row['key']] = row['value']
    end
  end
  File.write(File.join(dir, 'state.json'), JSON.generate(state))
end

Then(/^the job "([^"]+)" has these keys$/) do |id, table|
  dir = File.join(@home, '.claude', 'jobs', id)
  state = JSON.parse(File.read(File.join(dir, 'state.json')))
  table.hashes.each do |row|
    order = File.join(dir, 'order')
    actual = state[row['key']]
    actual = (File.read(order) if File.exist?(order)) if row['key'] == 'order'
    expected = row['value'] == 'none' ? nil : row['value']
    next if actual == expected

    raise "#{row['key']} is #{actual.inspect}, not #{expected.inspect}"
  end
end
