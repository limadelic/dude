Given(/^the local "([^"]+)" is$/) do |path, text|
  FileUtils.mkdir_p(File.dirname(File.join(@home, path)))
  File.write(File.join(@home, path), text)
end
