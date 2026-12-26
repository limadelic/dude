require 'json'

module MeSession
  def caller_session(name)
    rows = session_rows
    found = rows.select { |row| row['name'] == name }
    found = forks_named(rows, name) if found.empty?
    raise "@dude:#{name} matches #{found.size} sessions" unless found.size == 1

    found.first['sessionId']
  end

  def forks_named(rows, suffix)
    rows.select { |row| row['name'].to_s.end_with?(" ⑂ #{suffix}") }
  end

  def session_rows
    Dir.glob(File.join(@home, '.claude', 'sessions', '*.json')).map do |path|
      JSON.parse(File.read(path))
    end
  end
end
