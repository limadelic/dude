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
