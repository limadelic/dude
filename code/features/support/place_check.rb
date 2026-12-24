require 'json'

module PlaceCheck
  def in_folder(name, folder)
    raise 'no @roster tag: refusing to read the real home' unless @home

    state = job_state(name)
    expected = File.join(@home, folder)
    actual = state['cwd']
    raise "Expected #{expected}, got #{actual}" unless actual == expected
  end

  private

  def job_state(name)
    Dir.glob(File.join(@home, '.claude/jobs/*/state.json'))
      .map { |path| JSON.load_file(path) }
      .find { |job| job['name'] == name }
  end
end
