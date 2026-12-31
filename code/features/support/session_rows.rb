module SessionRows
  def seat_rows
    FileUtils.mkdir_p(home_claude('sessions'))
    Dir.glob(home_claude('session_rows', '*.json')).each do |row|
      File.rename(row, home_claude('sessions', File.basename(row)))
    end
  end

  def home_claude(*parts) = File.join(@home, '.claude', *parts)
end

World(SessionRows)

Before('@roster:removedclear') { seat_rows }
