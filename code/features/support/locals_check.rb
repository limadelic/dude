module LocalsCheck
  SECTION = /^## Locals\n(.*?)(?=^#|\z)/m
  ROSTER = 'dude/silos/silo/.claude/skills/silo/silos.json'

  def locals_check(path, table)
    expected = table.raw.map { |row| row.first.gsub('$HOME', home_path) }
    actual = locals_rows(path)
    return if actual == expected

    raise "Expected Locals #{expected} in #{path}, got #{actual}"
  end

  def roster_row_check(name, table)
    silos = JSON.load_file(File.join(home_path, ROSTER))['silos']
    actual = silos[name]
    return if actual == table.rows_hash

    raise "Expected roster row #{table.rows_hash} for #{name}, got #{actual}"
  end

  def locals_absent_check(path)
    text = File.read(File.join(home_path, path))
    raise "Expected no Locals in #{path}" if text.match?(SECTION)
  end

  def locals_rows(path)
    text = File.read(File.join(home_path, path))
    body = text[SECTION, 1]
    raise "No Locals in #{path}" unless body

    body.lines.map(&:strip).reject(&:empty?)
  end

  def home_path
    raise 'no @roster tag: refusing to read the real home' unless @home

    File.realpath(@home)
  end
end
