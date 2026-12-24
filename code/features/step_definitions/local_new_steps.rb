Given('the local {string} holds:') do |path, text|
  File.write(path.gsub('$HOME', @home), "#{text}\n")
end

Given('the human typed these words in the transcript:') do |table|
  rows = table.raw.flatten.each_with_index.map do |text, index|
    {
      type: 'user', origin: { kind: 'human' }, message: { content: text },
      timestamp: format('2035-01-06T09:%02d:00.000Z', index)
    }.to_json
  end
  File.write(File.join(@home, 'transcript.jsonl'), "#{rows.join("\n")}\n")
end

Then('the local {string} is:') do |path, text|
  actual = File.read(path.gsub('$HOME', @home))
  raise "local was:\n#{actual}" unless actual == "#{text}\n"
end

Then('no claude was run') do
  log = File.join(@bin, 'claude.log')
  raise 'claude was run' if File.exist?(log)
end
