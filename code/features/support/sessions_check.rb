module SessionsCheck
  SESSION_FILES = '.claude/{jobs,projects,sessions}/**/*'

  def remember_sessions
    @saved_sessions = session_files
  end

  def sessions_unchanged
    changed = difference(@saved_sessions.to_a, session_files.to_a)
    raise "Sessions changed: #{changed.map(&:first).uniq}" if changed.any?
  end

  private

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
