require 'fileutils'

module GlobalCheck
  TIME = Time.at(1_700_000_000)

  def global_path
    raise 'no @roster tag: refusing to touch the real home' unless @home

    File.join(@home, '.claude', 'CLAUDE.md')
  end

  def write_global(bytes)
    FileUtils.mkdir_p(File.dirname(global_path))
    File.binwrite(global_path, bytes)
    File.utime(TIME, TIME, global_path)
  end

  def move_global_away
    File.rename(global_path, File.join(@home, 'CLAUDE.md.away'))
  end

  def remember_global
    @global_saved = [File.binread(global_path), File.mtime(global_path)]
  end

  def global_unchanged
    actual = [File.binread(global_path), File.mtime(global_path)]
    raise 'the global CLAUDE.md changed' unless actual == @global_saved
  end
end
