require 'json'

module NumberCheck
  def number_check(table)
    wanted = table.raw.sort
    found = session_numbers.sort
    raise "Expected #{wanted}, got #{found}" unless found == wanted
  end

  private

  def session_numbers
    raise 'no @roster tag: refusing to read the real home' unless @home

    Dir.glob("#{@home}/.claude/jobs/*/state.json").map do |path|
      name = JSON.parse(File.read(path))['name']
      [File.read(File.join(File.dirname(path), 'order')), name]
    end
  end
end
