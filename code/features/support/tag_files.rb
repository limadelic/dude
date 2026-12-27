require 'fileutils'

module TagFiles
  PLACES = {
    'settings' => '.claude/settings.json',
    'bar' => '.claude/dude/bar.json',
    'off' => '.claude/dude/off.json'
  }.freeze
  KINDS = [*PLACES.keys, 'hook', 'jobs', 'pomo'].freeze

  def tag_kinds(scenario)
    pairs = scenario.tags.map do |tag|
      tag.name.delete_prefix('@').split(':', 2)
    end
    kept = pairs.select { |kind, _| KINDS.include?(kind) }
    kept.reverse.uniq(&:first).reverse
  end

  def tag_files(scenario)
    @hook_input = ''
    @pomo_status = File.join(@home, 'pomo.status') if @home
    tag_kinds(scenario).each { |kind, name| tag_file(kind, name) }
  end

  def tag_file(kind, name)
    case kind
    when 'jobs' then tag_jobs(name)
    when 'pomo' then tag_pomo(name)
    else tag_fixture(kind, name)
    end
  end

  def tag_fixture(kind, name)
    text = fixture_text(read_fixture(kind, name))
    place(kind, text)
    touch_off_transcripts(text) if kind == 'off'
  end

  def touch_off_transcripts(text)
    JSON.parse(text).each_value do |row|
      touch_transcript(row['id']) if row['id']
      FileUtils.mkdir_p(row['cwd']) if row['cwd']
    end
  end

  def read_fixture(kind, name, ext = '.json')
    source = File.join(DudeGrammar::FIXTURES, kind, "#{name}#{ext}")
    raise "no fixture file #{source}" unless File.exist?(source)

    File.read(source)
  end

  def fixture_text(text)
    text.gsub('$HOME', File.realpath(@home))
      .gsub('$DUDE', File.join(DudeGrammar::ROOT, 'bin', 'dude'))
  end

  def place(kind, text)
    return @hook_input = text if kind == 'hook'

    place_file(PLACES[kind], text)
  end

  def tag_jobs(name)
    source = File.join(DudeGrammar::FIXTURES, 'jobs', name)
    raise "no fixture folder #{source}" unless File.directory?(source)

    dest = File.join(@home, '.claude', 'jobs')
    FileUtils.mkdir_p(dest)
    FileUtils.cp_r(File.join(source, '.'), dest)
  end

  def tag_pomo(name)
    return if name == 'none'

    write_pomo(read_fixture('pomo', name, ''))
  end

  def write_pomo(text)
    label, ends, round = text.strip.split('|')
    minutes = ends[/\A\+(\d+)m\z/, 1].to_i
    ends_at = Time.now.to_i + minutes * 60
    File.write(@pomo_status, "#{label}|#{ends_at}|#{round}\n")
  end

  def tag_pomo_env
    @pomo_status ? { 'POMO_STATUS_FILE' => @pomo_status } : {}
  end

  def stop_pomo_timer
    lock = File.join(@home, 'pomo.lock')
    pid = File.exist?(lock) ? File.read(lock).to_i : 0
    Process.kill('TERM', -pid) if @pomo_status && pid.positive?
  rescue Errno::ESRCH
    nil
  end

  def place_file(rel, text)
    path = File.join(@home, rel)
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, text)
  end
end
