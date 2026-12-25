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
  edit_claude_job(id, 'cwd' => folder.gsub('$HOME', @home))
end

Given(/^the claude job "([^"]+)" is (busy|idle)$/) do |id, state|
  edit_claude_job(id, 'state' => state, 'status' => state)
end

Given(
  /^the parked dude "([^"]+)" in folder "([^"]+)" with id "([^"]+)"$/
) do |name, folder, id|
  path = File.join(@home, '.claude', 'dude', 'off.json')
  FileUtils.mkdir_p(File.dirname(path))
  File.write(path, JSON.generate(name => { 'id' => id, 'cwd' => folder }))
end

Then(/^the off\.json has the dude "([^"]+)"$/) do |name|
  path = File.join(@home, '.claude', 'dude', 'off.json')
  raise "no #{name} in off.json" unless JSON.parse(File.read(path)).key?(name)
end

Then(/^the off\.json has no dude "([^"]+)"$/) do |name|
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

Given(/^the transcript of session "([^"]+)" is gone$/) do |id|
  Dir.glob("#{@home}/.claude/projects/*/#{id}.jsonl") do |path|
    File.delete(path)
  end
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

Given(/^the job "([^"]+)" has these tmp files$/) do |id, table|
  tmp = File.join(@home, '.claude', 'jobs', id, 'tmp')
  FileUtils.mkdir_p(tmp)
  table.raw.flatten.each { |name| File.write(File.join(tmp, name), name) }
end

Then(/^the job "([^"]+)" now has these tmp files$/) do |id, table|
  tmp = File.join(@home, '.claude', 'jobs', id, 'tmp')
  expect_files(tmp, table.raw.flatten)
end

Then(/^the off folder "([^"]+)" has these tmp files$/) do |id, table|
  expect_files(off_folder(id), table.raw.flatten)
end

Then(/^the off folder "([^"]+)" is gone$/) do |id|
  raise "#{id} is still in off" if File.exist?(off_folder(id))
end

Then(/^the dude off folder is not there$/) do
  raise 'the off folder is there' if File.exist?(off_root)
end

Given(/^the dude off folder is a file$/) do
  FileUtils.mkdir_p(File.dirname(off_root))
  File.write(off_root, 'not a folder')
end

Given(/^the claude rm fails$/) do
  write_bin('rm.rb', "#!/bin/sh\necho 'rm refused' >&2\nexit 1\n", 0o755)
end

def off_root
  File.join(@home, '.claude', 'dude', 'off')
end

def off_folder(id)
  File.join(off_root, id)
end

def expect_files(dir, names)
  actual = File.directory?(dir) ? Dir.children(dir).sort : []
  expected = names.sort
  return if actual == expected

  raise "#{dir} has #{actual.inspect}, not #{expected.inspect}"
end

Given(
  /^the job "([^"]+)" of session "([^"]+)" went on as "([^"]+)" with flags$/
) do |id, session, resumed, table|
  dir = File.join(@home, '.claude', 'jobs', id)
  FileUtils.mkdir_p(dir)
  state = {
    'sessionId' => session, 'resumeSessionId' => resumed,
    'respawnFlags' => table.raw.flatten
  }
  File.write(File.join(dir, 'state.json'), JSON.generate(state))
  touch_transcript(resumed)
end

Given(
  /^the claude job "([^"]+)" named "([^"]+)" with no session is (\w+)$/
) do |id, name, state|
  live = state == 'live'
  row = claude_job(id, name, nil, live)
  put_claude_job('all.json', row, true)
  put_claude_job('live.json', row, live)
end

Given(/^a session named "([^"]+)" with id "([^"]+)"$/) do |name, id|
  dir = File.join(@home, '.claude', 'sessions')
  FileUtils.mkdir_p(dir)
  data = { 'name' => name, 'sessionId' => id }
  File.write(File.join(dir, "#{id}.json"), JSON.generate(data))
end

Given(/^the job "([^"]+)" has a tmp folder$/) do |id|
  FileUtils.mkdir_p(File.join(@home, '.claude', 'jobs', id, 'tmp'))
end

Given(/^the job "([^"]+)" has a locked folder "([^"]+)"$/) do |id, name|
  dir = File.join(@home, '.claude', 'jobs', id, 'tmp', name)
  FileUtils.mkdir_p(dir)
  File.chmod(0o000, dir)
  @locked_name = name
end

Then('the locked folder {string} of job {string} is still locked') do |name, id|
  dir = File.join(@home, '.claude', 'jobs', id, 'tmp', name)
  mode = File.stat(dir).mode & 0o777
  raise "#{name} is #{mode.to_s(8)}, not 0" if mode.positive?
end

Given(/^the off folder "([^"]+)" is left with these tmp files$/) do |id, table|
  dir = off_folder(id)
  FileUtils.mkdir_p(dir)
  table.raw.flatten.each { |name| File.write(File.join(dir, name), name) }
end

Given('the parked dude {string} with job {string} is in off.json') do |name,
                                                                        job|
  path = File.join(@home, '.claude', 'dude', 'off.json')
  FileUtils.mkdir_p(File.dirname(path))
  File.write(path, JSON.generate(name => { 'job' => job }))
end

After do
  next unless @locked_name

  Dir.glob(File.join(@home, '**', @locked_name)).each do |dir|
    File.chmod(0o755, dir)
  end
end
