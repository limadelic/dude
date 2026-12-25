SimpleCov.start do
  command_name ENV['SIMPLECOV_COMMAND_NAME'] || 'rspec'
  coverage_dir ENV['SIMPLECOV_DIR'] || 'coverage'
  enable_coverage :branch
end
