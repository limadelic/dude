require 'bundler'
require 'fileutils'
require 'json'
require 'open3'
require 'tmpdir'
require_relative '../support/gem_sandbox'
require_relative '../../lib/dude/status_line/bar_snapshot'

module UninstallSteps
  def sandbox_home = File.join(@root, 'home')

  def claude_file(rel) = File.join(sandbox_home, '.claude', rel)
end

World(UninstallSteps)

Before('@uninstall') do
  @root = File.realpath(Dir.mktmpdir('dude_uninstall_feature'))
  @deps = %w[thor cronex].flat_map do |name|
    Gem::Specification.find_by_name(name).full_require_paths
  end.join(':')
  %w[home gems tmp stubs].each { FileUtils.mkdir_p(File.join(@root, _1)) }
  %w[claude azor].each do |name|
    path = File.join(@root, 'stubs', name)
    File.write(path, "#!/bin/sh\nexit 1\n")
    File.chmod(0o755, path)
  end
end

After('@uninstall') do
  %w[dude silos].each do |rel|
    dir = claude_file(rel)
    File.chmod(0o755, dir) if File.directory?(dir)
  end
end
