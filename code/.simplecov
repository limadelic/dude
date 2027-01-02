require 'simplecov_json_formatter'

SimpleCov.start do
  command_name ENV['SIMPLECOV_COMMAND_NAME'] || 'rspec'
  coverage_dir ENV['SIMPLECOV_DIR'] || 'coverage'
  enable_coverage :branch
  track_files 'lib/**/*.rb'
  add_filter { |file| !file.project_filename.start_with?('/lib/') }
  formatter SimpleCov::Formatter::MultiFormatter.new(
    [SimpleCov::Formatter::HTMLFormatter, SimpleCov::Formatter::JSONFormatter]
  )
end
