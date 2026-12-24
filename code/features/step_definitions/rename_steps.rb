require 'fileutils'
require 'json'

def home_text(text)
  text.gsub('$HOME', File.realpath(@home))
end

def home_state_path(id)
  File.join(@home, '.claude', 'jobs', id, 'state.json')
end

Given(
  /^the job "([^"]+)" of session "([^"]+)" has these home keys$/
) do |id, session, table|
  dir = File.join(@home, '.claude', 'jobs', id)
  FileUtils.mkdir_p(dir)
  state = { 'sessionId' => session, 'name' => 'otter' }
  table.hashes.each { |row| state[row['key']] = home_text(row['value']) }
  File.write(home_state_path(id), JSON.generate(state))
end

Then(/^the job "([^"]+)" has these home keys$/) do |id, table|
  state = JSON.parse(File.read(home_state_path(id)))
  table.hashes.each do |row|
    expected = home_text(row['value'])
    actual = state[row['key']]
    next if actual == expected

    raise "#{row['key']} is #{actual.inspect}, not #{expected.inspect}"
  end
end

Given(
  /^the agent row of session "([^"]+)" runs in "([^"]+)"$/
) do |session, folder|
  %w[all.json live.json].each do |file|
    path = File.join(@bin, file)
    rows = JSON.parse(File.read(path))
    rows.each do |row|
      row['cwd'] = home_text(folder) if row['sessionId'] == session
    end
    File.write(path, JSON.generate(rows))
  end
end
