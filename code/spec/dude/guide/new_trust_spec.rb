require 'json'
require 'net/http'
require 'timeout'
require 'tmpdir'
require 'fileutils'
require 'dude/guide/server'
require_relative '../../support/made_up_pages'
require_relative '../../support/made_up_roster'

RSpec.describe Dude::Guide::Server do
  include_context 'made-up roster'
  include MadeUpPages

  LINE = 'dude+new+walter'
  LS = 'line=dude+ls&rows=24&cols=80'
  CLAUDE = [
    "#!#{RbConfig.ruby}",
    'require "io/wait"',
    'require "json"; require "fileutils"',
    "File.open(ENV.fetch('STARTED') + '.log', 'a') do |f|",
    "  f.puts ARGV.inspect + ' tty=' + $stdin.tty?.to_s",
    'end',
    "started = ENV.fetch('STARTED')",
    "if ARGV.first == 'agents'",
    "  name = File.exist?(started) ? File.read(started) : nil",
    "  rows = name ? [{ id: 'a1b2c3', name: name }] : []",
    '  puts JSON.generate(rows); exit 0',
    'end',
    "def job(name)",
    "  File.write(ENV.fetch('STARTED'), name)",
    "  home = ENV.fetch('HOME')",
    "  state = File.join(home, '.claude/jobs/a1b2c3/state.json')",
    "  FileUtils.mkdir_p(File.dirname(state))",
    "  File.write(state, '{\"sessionId\":\"s1\"}')",
    "  transcript = File.join(home, '.claude/projects/demo/s1.jsonl')",
    "  FileUtils.mkdir_p(File.dirname(transcript))",
    "  File.write(transcript, '')",
    'end',
    "name = ARGV[ARGV.index('--name') + 1]",
    "job(name) if File.exist?(ENV.fetch('TRUST_FILE'))",
    "exit 0 if File.exist?(ENV.fetch('TRUST_FILE'))",
    '(print "TRUST? "; $stdout.flush',
    '  exit 1 unless $stdin.wait_readable(3) && $stdin.gets.to_s.strip == "y"',
    '  File.write(ENV.fetch("TRUST_FILE"), "y")',
    '  job(ARGV[ARGV.index("--name") + 1]); exit 0) if $stdin.tty?',
    'puts "Workspace not trusted. Accept the trust prompt, then retry."',
    'exit 1'
  ].join("\n") + "\n"

  UP = [
    "#!#{RbConfig.ruby}",
    'require "json"',
    "started = ENV.fetch('STARTED')",
    "File.open(started + '.log', 'a') { |f| f.puts ARGV.inspect }",
    'case ARGV.first',
    "when 'agents'",
    "  name = File.exist?(started) ? File.read(started) : nil",
    "  rows = name ? [{ id: 'a1b2c3', name: name }] : []",
    '  puts JSON.generate(rows)',
    "when 'stop' then sleep 2.2",
    "when 'rm' then File.delete(started)",
    'else',
    "  File.write(started, ARGV[ARGV.index('--name') + 1])",
    "  print 'TRUST? '; $stdout.flush; sleep 20",
    'end'
  ].join("\n") + "\n"

  let(:page) { made_up_pages }
  let(:parts) { Struct.new(:call).new(nil) }
  let(:server) { described_class.new(Dude::Guide::Pages.new(page), parts) }
  let(:url) { URI(server.url) }
  let(:site) { "http://127.0.0.1:#{url.port}" }
  let(:cookie) { ask('GET', '/?' + url.query)['Set-Cookie'].to_s[/\A[^;]+/] }
  let(:mine) { { 'Cookie' => cookie, 'Origin' => site } }
  let(:bin) { Dir.mktmpdir }
  let(:trust) { File.join(bin, 'trusted') }
  let(:roster) { File.join(ENV.fetch('HOME'), '.claude/dude/roster.json') }
  let(:demo) { File.join(ENV.fetch('HOME'), 'demo') }
  let(:old_path) { ENV.fetch('PATH') }

  before do
    FileUtils.mkdir_p(demo)
    File.write(File.join(bin, 'claude'), CLAUDE)
    File.chmod(0o755, File.join(bin, 'claude'))
    ENV['PATH'] = "#{bin}:#{old_path}"
    ENV['TRUST_FILE'] = trust
    ENV['STARTED'] = File.join(bin, 'started')
    @cleared = ENV.to_h.slice(*ENV.keys.grep(/\A(BUNDLE|RUBYOPT|RUBYLIB)/))
    @cleared.each_key { ENV.delete(_1) }
    url
    @thread = Thread.new { Dir.chdir(demo) { server.call } }
    @thread.report_on_exception = false
  end

  after do
    @reader&.close
    server.stop
    @thread.join
  rescue IOError
    nil
  ensure
    ENV['PATH'] = old_path
    ENV.delete('TRUST_FILE')
    ENV.update(@cleared)
  end

  def ask(verb, path, headers = {}, body = nil)
    Net::HTTP.start('127.0.0.1', url.port) do |http|
      http.send_request(verb, path, body, headers)
    end
  end

  def code_for(line)
    body = "line=#{line}&rows=24&cols=80"
    JSON.parse(ask('POST', '/run', mine, body).body).fetch('code')
  end

  def open_new
    @reader = TCPSocket.new('127.0.0.1', url.port)
    @reader.write(request)
    heads = []
    Timeout.timeout(10) { heads << @reader.gets until heads.last == "\r\n" }
    heads.join[/^Run: (\S+)/, 1]
  end

  def request
    "POST /run HTTP/1.1\r\nHost: 127.0.0.1:#{url.port}\r\n" \
      "Origin: #{site}\r\nCookie: #{cookie}\r\n" \
      "Content-Length: #{form.size}\r\n\r\n#{form}"
  end

  def form
    @form ||= "line=#{LINE}&rows=24&cols=80&code=#{code_for(LINE)}"
  end

  def read_until(text)
    seen = +''
    fill(seen, text)
    seen
  rescue EOFError
    seen
  end

  def fill(seen, text)
    stop = clock + 10
    seen << take until seen.include?(text) || clock > stop
  end

  def take = @reader.wait_readable(0.2) ? @reader.readpartial(4096) : ''

  def clock = Process.clock_gettime(Process::CLOCK_MONOTONIC)

  def roster_text = File.exist?(roster) ? File.read(roster) : ''

  def key(id, text)
    ask('POST', '/keys', mine, "run=#{id}&keys=#{CGI.escape(text)}").code
  end

  it 'shows the trust question of the child after the reader says y' do
    id = open_new
    expect(read_until('TRUST?')).to include('TRUST?')
    expect(id).not_to be_nil
  end

  it 'makes the dude when the reader types y' do
    id = open_new
    read_until('TRUST?')
    expect(key(id, "y\n")).to eq '204'
    expect(read_until('exit=')).to include('made: walter')
    expect(File.read(roster)).to include('walter')
  end

  it 'fails in one line when the reader types another key' do
    id = open_new
    read_until('TRUST?')
    expect(key(id, "n\n")).to eq '204'
    output = read_until('exit=')
    expect(output.scan('failed:').size).to eq 1
    expect(roster_text).not_to include('walter')
  end

  it 'fails in one line when the reader types no key' do
    open_new
    read_until('TRUST?')
    expect(read_until('exit=').scan('failed:').size).to eq 1
    expect(ask('POST', '/run', mine, LS).code).to eq '200'
  end

  it 'gives 409 to a second start while the new run lives' do
    open_new
    read_until('TRUST?')
    expect(ask('POST', '/run', mine, form).code).to eq '409'
  end

  it 'gives no id to a dude ls run, so no keys reach it' do
    res = ask('POST', '/run', mine, LS)
    expect(res.to_hash.keys).not_to include('run')
    expect(ask('POST', '/keys', mine, 'run=x&keys=a').code).to eq '410'
  end

  it 'undoes the job when the reader stops at the trust question' do
    File.write(File.join(bin, 'claude'), UP)
    open_new
    read_until('TRUST?')
    @reader.close
    server.stop
    log = File.read(ENV.fetch('STARTED') + '.log')
    expect(log).to include('"stop"', '"rm"')
    expect(File.exist?(ENV.fetch('STARTED'))).to be false
    expect(roster_text).not_to include('walter')
    home = Dude::Dudes::Home.new(demo, nil, 'walter').path
    expect(File.exist?(home)).to be false
  end
end
