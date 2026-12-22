module SessionsCheck
  SESSION_FILES = '.claude/{jobs,projects,sessions}/**/*'

  def remember_sessions
    @saved_sessions = session_files
  end

  def sessions_unchanged
    changed = difference(@saved_sessions.to_a, session_files.to_a)
    raise "Sessions changed: #{changed.map(&:first).uniq}" if changed.any?
  end

  def only_job_color_changed(name, color)
    job = job_of(name)
    changed = changed_paths
    raise "Changed: #{changed}, not #{job}" unless changed == [job]

    color_check(name, job, color)
  end

  private

  def color_check(name, job, color)
    actual = color_of(job)
    expected = color_or_nil(color)
    raise "Color of #{name} is #{actual.inspect}" unless actual == expected
  end

  def changed_paths
    difference(@saved_sessions.to_a, session_files.to_a).map(&:first).uniq
      .reject { |path| path.end_with?('state.json.bak') }
  end

  def job_of(name)
    @saved_sessions.keys.find do |path|
      path.end_with?('state.json') && named_job?(@saved_sessions[path], name)
    end
  end

  def named_job?(text, name)
    JSON.parse(text.dup.force_encoding('UTF-8'))['name'] == name
  end

  def color_of(job)
    JSON.parse(File.read(File.join(@home, job)))['color']
  end

  def color_or_nil(color)
    color == 'default' ? nil : color
  end

  def difference(was, now)
    (was - now) | (now - was)
  end

  def session_files
    raise 'no @roster tag: refusing to read the real home' unless @home

    Dir.glob(SESSION_FILES, base: @home).to_h do |path|
      [path, session_content(File.join(@home, path))]
    end
  end

  def session_content(path)
    return File.readlink(path) if File.symlink?(path)

    File.file?(path) ? File.binread(path) : nil
  end
end
