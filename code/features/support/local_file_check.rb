module LocalFileCheck
  def local_file(path)
    raise 'no @roster tag: refusing to touch the real home' unless @home

    path.gsub('$HOME', @home)
  end

  def remember_local(path)
    file = local_file(path)
    @local_saved = [File.binread(file), File.mtime(file)]
  end

  def local_unchanged(path)
    file = local_file(path)
    actual = [File.binread(file), File.mtime(file)]
    raise 'the local changed' unless actual == @local_saved
  end

  def move_local_away(path)
    file = local_file(path)
    File.rename(file, "#{file}.away")
  end
end
