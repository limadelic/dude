require 'json'

module MeSession
  def session_id_of(name)
    row = session_rows.find { |found| found['name'] == name }
    raise "No session named #{name}" unless row

    row['sessionId']
  end

  def session_rows
    Dir.glob(File.join(@home, '.claude', 'sessions', '*.json')).map do |path|
      JSON.parse(File.read(path))
    end
  end
end
