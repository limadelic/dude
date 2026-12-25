require 'json'
require 'open3'

module Video1Hooks
  def video1_compact(words)
    path = File.join(@root, 'transcript.jsonl')
    rows = words.map { "#{JSON.generate(video1_typed(_1))}\n" }
    File.write(path, rows.join)
    video1_hook('PreCompact', 'transcript_path' => path)
    raise "compact hook failed: #{@out}#{@err}" unless @status.zero?
  end

  def video1_typed(words)
    {
      'type' => 'user', 'origin' => { 'kind' => 'human' },
      'message' => { 'content' => words },
      'timestamp' => '2035-01-06T09:00:00.000Z'
    }
  end

  def video1_merge_new
    text = video1_riley.sub(/^## New\n.*?(?=^## |\z)/m, '')
    File.write(
      video1_local, text.sub(/^- car: .*\n/) {
                      "#{_1}- wash the car\n"
                    }
    )
  end

  def video1_hook(event, data)
    out, err, status = Open3.capture3(
      video1_env, 'sh', '-c', video1_hook_line(event),
      stdin_data: video1_hook_json(event, data), chdir: video1_folder
    )
    record_result(out, err, status)
  end

  def video1_hook_line(event)
    groups = JSON.parse(video1_settings).dig('hooks', event)
    groups.first['hooks'].first['command']
  end

  def video1_hook_json(event, data)
    JSON.generate(
      {
        'session_id' => video1_session('dude'), 'cwd' => video1_folder,
        'hook_event_name' => event
      }.merge(data)
    )
  end
end
