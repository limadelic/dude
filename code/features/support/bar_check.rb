require 'fileutils'

module BarCheck
  TIME = Time.at(1_700_000_000)

  def settings_path
    raise 'no @roster tag: refusing to touch the real home' unless @home

    File.join(@home, '.claude', 'settings.json')
  end

  def write_settings(text)
    FileUtils.mkdir_p(File.dirname(settings_path))
    File.binwrite(settings_path, dude_text(text).b)
    File.utime(TIME, TIME, settings_path)
  end

  def dude_text(text)
    text.gsub('$DUDE', File.join(DudeGrammar::ROOT, 'bin', 'dude'))
  end

  def settings_check(text)
    expected = "#{dude_text(text)}\n"
    actual = File.read(settings_path)
    return if actual == expected

    raise "Expected settings.json:\n#{expected}got:\n#{actual}"
  end

  def remember_settings
    @settings_saved = [File.binread(settings_path), File.mtime(settings_path)]
  end

  def settings_unchanged
    actual = [File.binread(settings_path), File.mtime(settings_path)]
    raise 'the settings.json changed' unless actual == @settings_saved
  end
end
