require 'fileutils'
require 'json'

module FixtureLog
  REPO = File.expand_path('../../../..', __dir__)
  TYPE = 'application/vnd.cukes.fixtures+json'

  def fixture_log = @fixture_log ||= {}

  def log_fixture(tag, source)
    path = source.delete_prefix("#{REPO}/")
    fixture_log[tag] = fixture_log.fetch(tag, []) | [path]
  end

  def copy_home(name, dir)
    return unless dir && File.directory?(dir)

    @fixture_home = dir
    FileUtils.cp_r(File.join(dir, '.'), @home)
    log_fixture("@roster:#{name}", dir)
  end

  def log_attach
    attach(log_json, TYPE) if log_json
  end

  def log_json
    JSON.generate(fixture_log) if fixture_log.any?
  end
end
