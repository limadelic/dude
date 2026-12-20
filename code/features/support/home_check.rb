module HomeCheck
  def files_in_home(table)
    raise 'no @roster tag: refusing to read the real home' unless @home

    table.raw.each { |row| home_file_check(row.first.strip) }
  end

  def home_file_check(cell)
    absent = cell.match?(/\A\(.+\)\z/)
    path = File.join(@home, absent ? cell[1..-2] : cell)
    raise "Expected #{cell} in the home" if File.exist?(path) == absent
  end
end
