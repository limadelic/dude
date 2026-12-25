require 'fileutils'
require 'json'

module ClearedLoopSteps
  CLEARED = 'c1ea4ed0-0011-4000-8000-000000000011'.freeze

  def clear_session(job)
    path = File.join(@home, '.claude', 'jobs', job, 'state.json')
    state = JSON.parse(File.read(path))
    File.write(path, JSON.generate(state.merge('resumeSessionId' => CLEARED)))
    log = File.join(File.dirname(path), 'parent-transcript.jsonl')
    FileUtils.mv(log, @home)
  end

  def cleared_log(prompt)
    use = {
      'type' => 'tool_use', 'id' => 'tool-1', 'name' => 'CronCreate',
      'input' => { 'cron' => '*/15 * * * *', 'prompt' => prompt }
    }
    reply = {
      'type' => 'tool_result', 'tool_use_id' => 'tool-1',
      'content' => 'Scheduled recurring job c1ea0001 (Every 15 minutes).'
    }
    [use, reply].map { |item| cleared_line(item) }.join
  end

  def cleared_line(item)
    "#{JSON.generate('message' => { 'content' => [item] })}\n"
  end
end

World(ClearedLoopSteps)

Given('reef.kelp cleared its session and set the loop {string}') do |prompt|
  clear_session('5c2d7e10-0011-4000-8000-000000000011')
  dir = File.join(@home, '.claude', 'projects', '-reef')
  FileUtils.mkdir_p(dir)
  path = File.join(dir, "#{ClearedLoopSteps::CLEARED}.jsonl")
  File.write(path, cleared_log(prompt))
end
