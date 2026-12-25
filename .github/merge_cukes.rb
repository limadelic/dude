require 'json'
require 'cucumber/html_formatter'

parts, reports = ARGV

features = Dir["#{parts}/*.json"].flat_map { |file| JSON.load_file(file) }
features.sort_by! { |feature| feature['uri'] }
File.write("#{reports}/cucumber.json", JSON.pretty_generate(features))

messages = Dir["#{parts}/*.ndjson"].flat_map do |file|
  File.foreach(file).map { |line| JSON.parse(line) }
end
once = messages.group_by { |message| message.keys.first }
meta, starts, ends = %w[meta testRunStarted testRunFinished].map do |kind|
  once.delete(kind)
end
time = ->(message) { message.values.first['timestamp'].values }
finish = ends.max_by(&time)
finish['testRunFinished']['success'] = ends.all? do |message|
  message['testRunFinished']['success']
end
once['gherkinDocument'].sort_by! { |message| message['gherkinDocument']['uri'] }

File.open("#{reports}/report.html", 'w') do |file|
  Cucumber::HTMLFormatter::Formatter.new(file).process_messages(
    [meta.first, starts.min_by(&time), *once.values.flatten, finish]
  )
end
