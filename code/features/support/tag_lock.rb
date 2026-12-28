module TagLock
  def tag_lock(scenario)
    return if scenario.tags.map(&:name).include?('@lock:due')
    return if File.file?(File.join(@home, '.claude', 'dude'))

    place_file('.claude/dude/disk.lock', '')
  end
end
