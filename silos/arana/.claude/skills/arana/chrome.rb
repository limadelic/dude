CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
PROFILE = "/tmp/quijote.arana/profile"
FAKE_DIRS = ["/private/tmp/quijote.arana/spec/", "/tmp/quijote.arana/spec/"]
FAKE_TEXT = "#!/bin/sh\nprintf '%s\\n' \"$@\" > /tmp/quijote.arana/spec/args\n"
URL = /\A(http:|https:|file:|data:|about:)/

def refuse
  puts "refused"
  exit 1
end

def options(argv)
  refuse unless argv.size == 6
  opts = argv.each_slice(2).to_h
  refuse unless opts.keys.sort == %w[--port --size --url]
  port, size, url = opts.values_at("--port", "--size", "--url")
  refuse unless port =~ /\A\d+\z/ && size =~ /\A\d+x\d+\z/ && url =~ URL
  [port, size, url]
end

def chrome
  return CHROME unless ENV.key?("ARANA_CHROME_FAKE")
  path = File.realpath(ENV["ARANA_CHROME_FAKE"]) rescue nil
  abort "fake refused" unless path && FAKE_DIRS.any? { |d| path.start_with?(d) } && File.file?(path) && File.binread(path) == FAKE_TEXT
  path
end

def running?
  IO.popen(%w[ps -axo command], &:read).include?("--user-data-dir=#{PROFILE}")
end

port, size, url = options(ARGV)
program = chrome
refuse if running?
pid = Process.spawn(program, "--headless=new", "--user-data-dir=#{PROFILE}", "--incognito", "--remote-debugging-port=#{port}", "--window-size=#{size.tr('x', ',')}", "--no-first-run", "--disk-cache-size=1048576", url, out: File::NULL, err: File::NULL, pgroup: true)
Process.detach(pid)
puts pid
