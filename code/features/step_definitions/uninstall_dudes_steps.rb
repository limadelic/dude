require 'fileutils'
require 'json'

module UninstallDudesSteps
  def dom_dir = File.join(sandbox_home, 'dom')
end

World(UninstallDudesSteps)

After('@uninstall') do
  File.chmod(0o755, dom_dir) if File.directory?(dom_dir)
end
