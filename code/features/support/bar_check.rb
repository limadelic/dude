require 'fileutils'
require 'open3'

module BarCheck
  TIME = Time.at(1_700_000_000)
  STATUS_INPUT = '{"context_window":{"used_percentage":40},"rate_limits":{}}'

  def settings_path
    raise 'no @roster tag: refusing to touch the real home' unless @home

    File.join(@home, '.claude', 'settings.json')
  end

  def bar_file_path
    raise 'no @roster tag: refusing to touch the real home' unless @home

    File.join(@home, '.claude', 'dude', 'bar.json')
  end

  def write_settings(text)
    FileUtils.mkdir_p(File.dirname(settings_path))
    File.binwrite(settings_path, dude_text(text).b)
    File.utime(TIME, TIME, settings_path)
  end

  def write_bar_file(text)
    FileUtils.mkdir_p(File.dirname(bar_file_path))
    File.binwrite(bar_file_path, text.b)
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

  def bar_file_check(text)
    expected = "#{text}\n"
    actual = File.read(bar_file_path)
    return if actual == expected

    raise "Expected bar.json:\n#{expected}got:\n#{actual}"
  end

  def remember_settings
    @settings_saved = [File.binread(settings_path), File.mtime(settings_path)]
  end

  def settings_unchanged
    actual = [File.binread(settings_path), File.mtime(settings_path)]
    raise 'the settings.json changed' unless actual == @settings_saved
  end

  def remember_bar_file
    @bar_saved = File.binread(bar_file_path)
  end

  def bar_file_unchanged
    actual = File.binread(bar_file_path)
    raise 'the bar.json changed' unless actual == @bar_saved
  end

  def record_path
    raise 'no @roster tag: refusing to touch the real home' unless @home

    File.join(@home, '.claude', 'dude', 'settings.json')
  end

  def write_record(text)
    FileUtils.mkdir_p(File.dirname(record_path))
    File.binwrite(record_path, dude_text(text).b)
  end

  def record_check(text)
    expected = "#{dude_text(text)}\n"
    actual = File.read(record_path)
    return if actual == expected

    raise "Expected record:\n#{expected}got:\n#{actual}"
  end

  def record_state = File.exist?(record_path) ? File.binread(record_path) : nil

  def remember_record
    @record_saved = record_state
  end

  def record_unchanged
    raise 'the record changed' unless record_state == @record_saved
  end

  def status_line_run
    @screen, errors, status = Open3.capture3(
      { 'HOME' => @home }, 'zsh', '-lic', 'dude status_line',
      stdin_data: STATUS_INPUT, chdir: Dir.pwd
    )
    @output = @screen + errors
    @status = status.exitstatus
  end
end
