module RowPlace
  FIELDS = %w[cwd originCwd linkScanPath].freeze

  def put_row(name, folder)
    place = File.join(File.realpath(@home), folder)
    put_job(name) unless row_path(name)
    link = put_link(row_state(name)['sessionId'], place)
    put_fields(name, place, link)
    put_live(name, place)
  end

  def put_live(name, place)
    id = row_state(name)['sessionId']
    path = File.join(@home, '.claude', 'sessions', "#{id}.json")
    FileUtils.mkdir_p(File.dirname(path))
    row = { 'sessionId' => id, 'name' => name, 'cwd' => place }
    File.write(path, JSON.generate(row))
  end

  def label_check(name, folder)
    state = row_state(name)
    place = File.join(@home, folder)
    link = link_of(place, state['sessionId'])
    raise "no transcript at #{link}" unless File.file?(link)

    same!([place, place, link], state.values_at(*FIELDS))
  end

  def live_check(name, folder)
    id = row_state(name)['sessionId']
    same!([File.join(@home, folder)], live_folders(id).uniq)
  end

  private

  def put_job(name)
    roster = JSON.load_file(File.join(@home, '.claude/dude/roster.json'))
    id = roster['silos'][name]['id']
    path = File.join(@home, '.claude', 'jobs', id[0, 8], 'state.json')
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, JSON.generate('name' => name, 'sessionId' => id))
  end

  def same!(wanted, actual)
    raise "Expected #{wanted}, got #{actual}" unless actual == wanted
  end

  def put_fields(name, place, link)
    fields = FIELDS.zip([place, place, link]).to_h
    text = JSON.generate(row_state(name).merge(fields))
    File.write(row_path(name), text)
  end

  def put_link(id, place)
    old = Dir.glob(File.join(@home, ".claude/projects/*/#{id}.jsonl")).first
    link = link_of(place, id)
    FileUtils.mkdir_p(File.dirname(link))
    FileUtils.mv(old, link)
    link
  end

  def link_of(place, id)
    folder = place.gsub(%r{[/.]}, '-')
    File.join(@home, '.claude', 'projects', folder, "#{id}.jsonl")
  end

  def row_state(name) = JSON.load_file(row_path(name))

  def row_path(name)
    Dir.glob(File.join(@home, '.claude/jobs/*/state.json'))
      .find { |path| JSON.load_file(path)['name'] == name }
  end

  def live_folders(id)
    Dir.glob(File.join(@home, '.claude/sessions/*.json'))
      .map { |path| JSON.load_file(path) }
      .select { |row| row['sessionId'] == id }.map { |row| row['cwd'] }
  end
end
