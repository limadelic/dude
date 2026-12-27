module TagLock
  def tag_lock(scenario)
    return if scenario.tags.map(&:name).include?('@lock:due')

    place_file('.claude/dude/disk.lock', '')
  end
end
