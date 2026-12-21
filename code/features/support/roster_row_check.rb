require 'json'

module RosterRowCheck
  ROSTER = 'dude/silos/silo/.claude/skills/silo/silos.json'

  def roster_row_check(name, table)
    raise 'no @roster tag: refusing to read the real home' unless @home

    silos = JSON.load_file(File.join(File.realpath(@home), ROSTER))['silos']
    actual = silos[name]
    return if actual == table.rows_hash

    raise "Expected roster row #{table.rows_hash} for #{name}, got #{actual}"
  end
end
