module HomeCheck
  def files_in_home(table)
    raise 'no @roster tag: refusing to read the real home' unless @home

    table.raw.each { |row| home_file_check(row.first.strip) }
  end

  def home_words_check(folder, word)
    files = home_files(folder)
    raise "no files under #{folder}" if files.empty?

    files.each do |path|
      raise "Found #{word} in #{path}" if File.read(path).match?(/\b#{word}\b/)
    end
  end

  def home_files(folder)
    raise 'no @roster tag: refusing to read the real home' unless @home

    Dir.glob(File.join(@home, folder, '**', '*'))
      .select { |path| File.file?(path) }
  end

  def home_file_check(cell)
    absent = cell.match?(/\A\(.+\)\z/)
    path = File.join(@home, absent ? cell[1..-2] : cell)
    raise "Expected #{cell} in the home" if File.exist?(path) == absent
  end
end
