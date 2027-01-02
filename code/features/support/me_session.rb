require 'json'

module MeSession
  def caller_id(name)
    path, row = session_for(name)
    log_session(name, path)
    row['sessionId']
  end

  def session_for(name)
    rows = session_rows
    found = rows.select { |_, row| row['name'] == name }
    found = forks_named(rows, name) if found.empty?
    raise "@dude:#{name} matches #{found.size} sessions" unless found.size == 1

    found.first
  end

  def forks_named(rows, suffix)
    rows.select { |_, row| row['name'].to_s.end_with?(" ⑂ #{suffix}") }
  end

  def session_rows
    paths = Dir.glob(File.join(@home, '.claude', 'sessions', '*.json'))
    paths.select { File.file?(_1) }.map { [_1, JSON.parse(File.read(_1))] }
  end

  def log_session(name, path)
    source = File.join(@fixture_home.to_s, path.delete_prefix(@home))
    log_fixture("@dude:#{name}", source) if File.exist?(source)
  end
end
