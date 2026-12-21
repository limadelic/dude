require 'json'

module RosterRowCheck
  ROSTER = 'dude/silos/silo/.claude/skills/silo/silos.json'

  def roster_row_check(name, table)
    silos = JSON.load_file(File.join(home_path, ROSTER))['silos']
    actual = silos[name]
    return if actual == table.rows_hash

    raise "Expected roster row #{table.rows_hash} for #{name}, got #{actual}"
  end
end
