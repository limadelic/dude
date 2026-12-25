require 'json'
require 'fileutils'

module OldJob
  def old_job(id, live, changes)
    path = job_file(live)
    row = JSON.load_file(path).merge('createdAt' => '2030-01-02T00:00:00.000Z')
    File.write(path, JSON.generate(row))
    save_old_job(id, row.merge(changes))
  end

  def job_file(name)
    Dir.glob("#{@home}/.claude/jobs/*/state.json")
      .find { |path| JSON.load_file(path)['name'] == name }
  end

  def save_old_job(id, row)
    dir = "#{@home}/.claude/jobs/#{id}"
    FileUtils.mkdir_p(dir)
    File.write("#{dir}/state.json", JSON.generate(row))
  end
end

World(OldJob)

OLD_JOB = 'an old {word} job {string} named {string} ' \
          'shares the session of {string}'.freeze

Given(OLD_JOB) do |state, id, name, live|
  old_job(
    id, live, 'name' => name, 'state' => state,
    'createdAt' => '2030-01-01T00:00:00.000Z'
  )
end
