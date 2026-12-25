Given('a false eli program is on the PATH') do
  script = "#!/bin/sh\ntouch '#{@home}/eli_ran'\necho FALSE\nexit 9\n"
  write_bin('eli', script, 0o755)
end

Given(/^the local "([^"]+)" is$/) do |path, text|
  FileUtils.mkdir_p(File.dirname(File.join(@home, path)))
  File.write(File.join(@home, path), text)
end

Given('the roster paths point into the home') do
  path = File.join(@home, '.claude', 'dude', 'roster.json')
  File.write(path, File.read(path).gsub("\$HOME", File.realpath(@home)))
end
