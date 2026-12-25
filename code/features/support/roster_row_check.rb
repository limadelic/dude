require 'json'

module RosterRowCheck
  ROSTER = '.claude/dude/roster.json'.freeze
  OLD_ROSTER = 'dude/silos/silo/.claude/skills/silo/silos.json'.freeze

  def roster_row_check(name, table, roster = ROSTER)
    silos = JSON.load_file(File.join(home_path, roster))['silos']
    actual = silos[name]
    expected = expected_row(table)
    return if actual == expected

    raise "Expected roster row #{expected} for #{name}, got #{actual}"
  end

  def roster_row_absent_check(name)
    path = File.join(home_path, ROSTER)
    return unless File.exist?(path)
    return unless JSON.load_file(path)['silos'].key?(name)

    raise "Expected no roster row for #{name}"
  end

  def expected_row(table)
    table.rows_hash.transform_values { |value| value.gsub('$HOME', home_path) }
  end
end
