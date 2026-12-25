Given(/^the local "([^"]+)" is$/) do |path, text|
  FileUtils.mkdir_p(File.dirname(File.join(@home, path)))
  File.write(File.join(@home, path), text)
end

Given('the roster paths point into the home') do
  path = File.join(@home, '.claude', 'dude', 'roster.json')
  File.write(path, File.read(path).gsub("\$HOME", File.realpath(@home)))
end
