require 'json'

module HistoryCheck
  def remember_history(name)
    @saved_histories ||= {}
    @saved_histories[name] = history(name)
  end

  def history_unchanged(name)
    was = @saved_histories.fetch(name)
    now = history(name)
    raise "History of #{name}: was #{was}, is #{now}" unless now == was
  end

  private

  def history(name)
    transcript = history_path(name)
    folder = transcript.delete_suffix('.jsonl')
    texts(folder).merge('transcript' => File.read(transcript))
  end

  def texts(folder)
    files = Dir.glob('**/*', base: folder)
      .select { |path| File.file?(File.join(folder, path)) }
    files.to_h { |path| [path, File.read(File.join(folder, path))] }
  end

  def history_path(name)
    raise 'no @roster tag: refusing to read the real home' unless @home

    states = Dir.glob(File.join(@home, '.claude/jobs/*/state.json'))
    states.map { |path| JSON.load_file(path) }
      .find { |state| state['name'] == name }.fetch('linkScanPath')
  end
end
