module StatusLineHelpers
  MODEL_IDS = {
    haiku: 'claude-haiku-4-5',
    sonnet: 'claude-sonnet-4-5',
    opus: 'claude-opus-4-8'
  }

  def verify_status_section_empty(section_name, section)
    msg = "Expected empty section, got '#{section.cleaned}'"
    raise msg unless section.cleaned.strip.empty?
  end

  def status_json
    return super unless @models_transcript

    json = JSON.parse(super)
    json['rate_limits'] = {}
    json['transcript_path'] = @models_transcript
    json.to_json
  end

  def write_models_transcript(models)
    lines = models.flat_map do |family, data|
      Array.new(data[:count]) { |i| transcript_line(family, i) }
    end
    @models_transcript = File.join(ENV.fetch('HOME'), 'models.jsonl')
    File.write(@models_transcript, lines.join)
  end

  def usage_line(percent)
    usage = { input_tokens: percent * CONTEXT_TOKENS_PER_PERCENT }
    JSON.generate(type: 'assistant', message: { usage: usage })
  end

  def transcript_line(family, index)
    message = { id: "msg_#{family}_#{index}", model: MODEL_IDS[family] }
    "#{JSON.generate(message: message)}\n"
  end
end
