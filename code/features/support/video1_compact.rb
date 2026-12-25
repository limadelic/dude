require 'json'
require 'open3'

module Video1Compact
  def video1_compact(words)
    path = File.join(@root, 'transcript.jsonl')
    File.write(path, "#{JSON.generate(video1_typed(words))}\n")
    out, err, status = Open3.capture3(
      video1_env, 'sh', '-c', video1_compact_hook,
      stdin_data: video1_compact_json(path), chdir: video1_folder
    )
    raise "compact hook failed: #{out}#{err}" unless status.success?
  end

  def video1_typed(words)
    {
      'type' => 'user', 'origin' => { 'kind' => 'human' },
      'message' => { 'content' => words },
      'timestamp' => '2035-01-06T09:00:00.000Z'
    }
  end

  def video1_compact_hook
    groups = JSON.parse(video1_settings).dig('hooks', 'PreCompact')
    groups.first['hooks'].first['command']
  end

  def video1_compact_json(path)
    JSON.generate(
      'session_id' => video1_session('dude'), 'cwd' => video1_folder,
      'hook_event_name' => 'PreCompact', 'transcript_path' => path
    )
  end
end
