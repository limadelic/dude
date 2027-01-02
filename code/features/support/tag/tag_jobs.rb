module TagJobs
  def tag_jobs(name)
    source = jobs_source(name)
    dest = File.join(@home, '.claude', 'jobs')
    FileUtils.mkdir_p(dest)
    FileUtils.cp_r(File.join(source, '.'), dest)
    Dir.glob(File.join(dest, '**', '*.jsonl')).each { fill_job(_1) }
  end

  def jobs_source(name)
    source = fixture_of('jobs', name)
    raise "no fixture folder jobs/#{name}" unless File.directory?(source.to_s)

    log_fixture("@jobs:#{name}", source)

    source
  end

  def fill_job(file)
    File.write(file, fixture_text(File.read(file)))
  end
end
