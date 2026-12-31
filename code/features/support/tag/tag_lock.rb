module TagLock
  def tag_lock(scenario)
    names = scenario.tags.map(&:name)
    return unless names.any? { _1.start_with?('@hook:') }
    return if names.include?('@lock:due')
    return if File.file?(File.join(@home, '.claude', 'dude'))

    place_file('.claude/dude/disk.lock', '')
  end
end
