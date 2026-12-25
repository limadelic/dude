module StatusLineHelpers
  MODEL_IDS = {
    haiku: 'claude-haiku-4-5',
    sonnet: 'claude-sonnet-4-5',
    opus: 'claude-opus-4-8'
  }

  def status_json
    json = JSON.parse(super)
    json['transcript_path'] = @session_log if @session_log
    json = models_json(json) if @models_transcript
    json.to_json
  end

  def models_json(json)
    json.merge('rate_limits' => {}, 'transcript_path' => @models_transcript)
  end

  def write_models_transcript(models)
    lines = models.flat_map do |family, data|
      Array.new(data[:count]) { |i| transcript_line(family, i) }
    end
    @models_transcript = File.join(ENV.fetch('HOME'), 'models.jsonl')
    File.write(@models_transcript, lines.join)
  end

  def transcript_line(family, index)
    message = { id: "msg_#{family}_#{index}", model: MODEL_IDS[family] }
    "#{JSON.generate(message: message)}\n"
  end
end
