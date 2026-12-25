require 'json'
require 'open3'

module RoundTripHooks
  def trip_compact(words)
    path = File.join(@root, 'transcript.jsonl')
    rows = words.map { "#{JSON.generate(trip_typed(_1))}\n" }
    File.write(path, rows.join)
    trip_hook('PreCompact', 'transcript_path' => path)
    raise "compact hook failed: #{@out}#{@err}" unless @status.zero?
  end

  def trip_typed(words)
    {
      'type' => 'user', 'origin' => { 'kind' => 'human' },
      'message' => { 'content' => words },
      'timestamp' => '2035-01-06T09:00:00.000Z'
    }
  end

  def trip_merge_new
    text = trip_riley.sub(/^## New\n.*?(?=^## |\z)/m, '')
    merged = text.sub(/^- car: .*\n/) { "#{_1}- wash the car\n" }
    File.write(trip_local, merged)
  end

  def trip_hook(event, data)
    out, err, status = Open3.capture3(
      trip_env, 'sh', '-c', trip_hook_line(event),
      stdin_data: trip_hook_json(event, data), chdir: trip_folder
    )
    record_result(out, err, status)
  end

  def trip_hook_line(event)
    groups = JSON.parse(trip_settings).dig('hooks', event)
    groups.first['hooks'].first['command']
  end

  def trip_hook_json(event, data)
    JSON.generate(
      {
        'session_id' => trip_session('dude'), 'cwd' => trip_folder,
        'hook_event_name' => event
      }.merge(data)
    )
  end
end
