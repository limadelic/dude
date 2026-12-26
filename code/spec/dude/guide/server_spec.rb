require 'net/http'
require 'timeout'
require 'tmpdir'
require 'dude/guide/server'
require_relative '../../support/made_up_pages'
require_relative '../../support/made_up_roster'

RSpec.describe Dude::Guide::Server do
  include_context 'made-up roster'
  include MadeUpPages

  let(:folder) { Dir.mktmpdir }
  let(:page) { made_up_pages }
  let(:parts) { Struct.new(:call).new(nil) }
  let(:server) { described_class.new(Dude::Guide::Pages.new(page), parts) }
  let(:url) { URI(server.url) }
  let(:site) { "http://127.0.0.1:#{url.port}" }
  let(:cookie) { ask('GET', '/?' + url.query)['Set-Cookie'].to_s[/\A[^;]+/] }
  let(:mine) { { 'Cookie' => cookie, 'Origin' => site } }
  let(:form) { 'line=dude+ls&rows=24&cols=80' }

  before do
    url
    fake 'exit 0'
    @thread = Thread.new { server.call }
    @thread.report_on_exception = false
  end

  after do
    server.stop
    @thread.join
  rescue IOError
    nil
  end

  def ask(verb, path, headers = {}, body = nil)
    Net::HTTP.start('127.0.0.1', url.port, read_timeout: 10) do |http|
      http.send_request(verb, path, body, headers)
    end
  end

  def raw(text)
    TCPSocket.open('127.0.0.1', url.port) do |io|
      io.write(text)
      io.read
    end
  end

  def run(line, headers = mine)
    ask('POST', '/run', headers, "line=#{line}&rows=24&cols=80")
  end

  def fake(script)
    child = ['env', '-u', 'RUBYOPT', '-u', 'RUBYLIB', RbConfig.ruby, '-e']
    stub_const('Dude::Guide::Run::DUDE', [*child, script])
  end

  it 'swaps the token one time for a cookie of the site' do
    first = ask('GET', "/?#{url.query}")
    expect(first.code).to eq '302'
    expect(first['Location']).to eq '/matrix.html'
    expect(first['Set-Cookie'])
      .to match(/\Adude_guide_#{url.port}=\S+; HttpOnly; SameSite=Strict/)
    expect(ask('GET', "/?#{url.query}").code).to eq '403'
  end

  it 'listens only on 127.0.0.1' do
    door = server.instance_variable_get(:@door)
    expect(door.local_address.ip_address).to eq '127.0.0.1'
  end

  it 'refuses the page with no token and no cookie at all' do
    expect(ask('GET', '/').code).to eq '403'
    expect(ask('GET', '/?token=wrong').code).to eq '403'
    expect(ask('GET', '/matrix.html').code).to eq '403'
  end

  it 'refuses a token of another length with no error' do
    expect(ask('GET', '/?token=short').code).to eq '403'
    expect(ask('GET', "/?token=#{'a' * 200}").code).to eq '403'
  end

  it 'never gives the token back in a refusal' do
    refused = ask('GET', "/?token=#{'a' * 200}")
    expect(refused.body.to_s).not_to include url.query
    expect(refused.to_hash.values.flatten.join).not_to include url.query
  end

  it 'gives a page only with the cookie' do
    expect(ask('GET', '/matrix.html').code).to eq '403'
    expect(ask('GET', '/matrix.html', mine).body).to include 'dude-live'
    expect(ask('GET', '/none.html', mine).code).to eq '404'
  end

  it 'refuses a missing Host and a second Host' do
    expect(raw("GET /matrix.html HTTP/1.1\r\n\r\n"))
      .to start_with 'HTTP/1.1 403'
    twice = "Host: 127.0.0.1:#{url.port}\r\n"
    expect(raw("GET / HTTP/1.1\r\n#{twice}#{twice}\r\n"))
      .to start_with 'HTTP/1.1 400'
  end

  it 'refuses another host, a rebound name and another port' do
    names = ['localhost', 'evil.example', "127.0.0.1:#{url.port + 1}"]
    codes = names.map do |name|
      ask('GET', '/guide.css', mine.merge('Host' => name)).code
    end
    expect(codes).to all eq '403'
  end

  it 'refuses another host on the page too' do
    answer = ask('GET', '/dude.png', 'Host' => "localhost:#{url.port}")
    expect(answer.code).to eq '403'
  end

  context 'with parts' do
    let(:parts) do
      words = { title: 'The Guide', book: '<p>one</p>' }
      Struct.new(:call).new(words)
    end

    it 'fills the page from the parts' do
      body = ask('GET', '/matrix.html', mine).body
      expect(body).to include '<title>The Guide</title>',
        '<main id="book"><p>one</p></main>'
    end
  end

  context 'with a source that counts its calls' do
    let(:calls) { [] }
    let(:parts) do
      -> { calls << 1 && { title: 'The Guide', book: '<p>one</p>' } }
    end

    it 'asks the source for the book one time for two pages' do
      ask('GET', '/matrix.html', mine)
      ask('GET', '/matrix.html', mine)
      expect(calls.size).to eq 1
    end
  end

  it 'gives the css and the js with their types and the cookie' do
    css = ask('GET', '/guide.css', mine)
    js = ask('GET', '/guide.js', mine)
    expect([css.code, css['Content-Type']])
      .to eq ['200', 'text/css; charset=utf-8']
    expect([js.code, js['Content-Type']])
      .to eq ['200', 'text/javascript; charset=utf-8']
    expect(css.body).to eq File.binread(File.join(page, 'guide.css'))
    expect(js.body).to eq File.binread(File.join(page, 'guide.js'))
  end

  it 'refuses the css and the js with no cookie' do
    expect(ask('GET', '/guide.css').code).to eq '403'
    expect(ask('GET', '/guide.js').code).to eq '403'
  end

  it 'gives no other path, a picture included' do
    expect(ask('GET', '/dude.png', mine).code).to eq '404'
  end

  it 'has no inline script but the json block' do
    body = ask('GET', '/matrix.html', mine).body
    tags = body.scan(/<script[^>]*>/).reject { _1.include?(' src=') }
    expect(tags)
      .to eq ['<script type="application/json" id="search_index">']
  end

  it 'locks each answer down' do
    page = ask('GET', '/matrix.html', mine)
    expect(page['Content-Security-Policy']).to eq [
      "default-src 'self'; script-src 'self'",
      "style-src 'self' 'unsafe-inline'; img-src 'self' https://xvcd.org",
      "font-src 'self'; object-src 'none'; base-uri 'none'",
      "form-action 'self'; frame-ancestors 'none'"
    ].join('; ')
    expect(page['Cache-Control']).to eq 'no-store'
    expect(page['Referrer-Policy']).to eq 'no-referrer'
  end

  it 'gives the icon as an empty 204 with no cookie' do
    icon = ask('GET', '/favicon.ico')
    expect([icon.code, icon.body.to_s]).to eq ['204', '']
  end

  it 'refuses the icon on another host and any other icon path' do
    expect(ask('GET', '/favicon.ico', 'Host' => "localhost:#{url.port}").code)
      .to eq '403'
    expect(ask('GET', '/favicon.ico/x').code).to eq '404'
    expect(ask('GET', '/favicon.icon').code).to eq '404'
  end

  it 'runs the words and ends with the exit code' do
    fake 'print "\e[32m#{ARGV} #{$stdout.tty?}"; exit 3'
    answer = run('dude+ls')
    expect(answer.code).to eq '200'
    expect(answer.body).to end_with %(\e[32m["ls"] true\e]777;exit=3\a)
  end

  it 'streams the real no session answer unchanged' do
    fake 'print "failed: no session"; exit 1'
    expect(run('dude+local+riley').body)
      .to include %(failed: no session\e]777;exit=1\a)
  end

  it 'gives the command the size of the page before it starts' do
    fake 'require "io/console"; print $stdout.winsize'
    answer = ask('POST', '/run', mine, 'line=dude+ls&rows=30&cols=99')
    expect(answer.body).to include %([30, 99]\e]777;exit=0)
  end

  it 'refuses a size that is not 1 to 500 and starts nothing' do
    started = "#{folder}/started"
    fake "File.write('#{started}', 'ran')"
    sizes = [
      'rows=0&cols=80', 'rows=-1&cols=80', 'rows=501&cols=80',
      'rows=tall&cols=80', 'cols=80'
    ]
    codes = sizes.map do |size|
      ask('POST', '/run', mine, "line=dude+ls&#{size}").code
    end
    expect(codes).to all eq '400'
    expect(File.exist?(started)).to be false
  end

  it 'gives one run to two requests at the same time' do
    fake 'sleep 0.5; print "done"'
    headers = mine
    codes = Array.new(2) { Thread.new { run('dude+ls', headers).code } }
    expect(codes.map(&:value).sort).to eq %w[200 409]
  end

  it 'drops a client that sends nothing' do
    stub_const('Dude::Guide::Request::WAIT', 0.2)
    reader = TCPSocket.new('127.0.0.1', url.port)
    expect(Timeout.timeout(5) { reader.read }).to include 'HTTP/1.1 408'
  end

  it 'drops a client that sends half a request' do
    stub_const('Dude::Guide::Request::WAIT', 0.2)
    reader = TCPSocket.new('127.0.0.1', url.port)
    reader.write("GET / HTTP/1.1\r\n")
    expect(Timeout.timeout(5) { reader.read }).to include 'HTTP/1.1 408'
  end

  it 'drops a client that sends one byte now and then' do
    stub_const('Dude::Guide::Request::WAIT', 0.2)
    reader = TCPSocket.new('127.0.0.1', url.port)
    drip = Thread.new do
      loop do
        reader.write('a')
        IO.select(nil, nil, nil, 0.05)
      end
    rescue IOError, SystemCallError
      nil
    end
    expect(Timeout.timeout(5) { reader.read }).to include 'HTTP/1.1 408'
  ensure
    drip&.kill
  end

  it 'serves the page while a half request waits' do
    reader = TCPSocket.new('127.0.0.1', url.port)
    reader.write("GET / HTTP/1.1\r\n")
    expect(ask('GET', '/matrix.html', mine).code).to eq '200'
  ensure
    reader&.close
  end

  [
    'dude+rm', 'dude', 'ls', 'dude+ls+on', 'dude+ls%3Bid', "dude+%27ls", ''
  ].each do |line|
    it "refuses the line #{line.inspect}" do
      expect(run(line).code).to eq '422'
    end
  end

  it 'refuses a run with no cookie, no origin or another origin' do
    codes = [
      { 'Origin' => site }, { 'Cookie' => cookie },
      mine.merge('Origin' => 'http://evil.example'),
      mine.merge('Origin' => 'null')
    ].map { |headers| run('dude+ls', headers).code }
    expect(codes).to all eq '403'
  end

  it 'never runs on a GET' do
    expect(ask('GET', "/run?#{form}", mine).code).to eq '404'
  end

  it 'refuses a body that is too long' do
    expect(run('a' * 5000).code).to eq '413'
  end

  it 'refuses another verb' do
    expect(ask('DELETE', '/run', mine).code).to eq '405'
  end

  it 'refuses a head that is too long' do
    expect(ask('GET', '/', 'X-Long' => 'a' * 20_000).code).to eq '431'
  end

  it 'goes on when the handles run out for a moment' do
    door = server.instance_variable_get(:@door)
    raised = false
    allow(door).to receive(:accept).and_wrap_original do |accept|
      next accept.call if raised

      raised = true
      raise Errno::EMFILE
    end
    expect(ask('GET', '/favicon.ico').code).to eq '204'
    expect(ask('GET', '/favicon.ico').code).to eq '204'
  end

  it 'goes on when a reader hangs up before the accept' do
    door = server.instance_variable_get(:@door)
    raised = false
    allow(door).to receive(:accept).and_wrap_original do |accept|
      next accept.call if raised

      raised = true
      raise Errno::ECONNABORTED
    end
    expect(ask('GET', '/favicon.ico').code).to eq '204'
  end

  it 'goes on when the system runs out of files for a moment' do
    door = server.instance_variable_get(:@door)
    raised = false
    allow(door).to receive(:accept).and_wrap_original do |accept|
      next accept.call if raised

      raised = true
      raise Errno::ENFILE
    end
    expect(ask('GET', '/favicon.ico').code).to eq '204'
  end

  context 'when a command runs' do
    let(:mark) { "#{folder}/pid" }

    before do
      fake "File.write('#{mark}', $$.to_s); print 'up'; $stdout.flush; sleep"
      @reader = TCPSocket.new('127.0.0.1', url.port)
      @reader.write(
        "POST /run HTTP/1.1\r\nHost: 127.0.0.1:#{url.port}\r\n",
        "Origin: #{site}\r\nCookie: #{cookie}\r\n",
        "Content-Length: #{form.size}\r\n\r\n", form
      )
      Timeout.timeout(10) { nil until @reader.gets.include?('up') }
    end

    after { @reader.close }

    def gone?(pid)
      Process.kill(0, pid)
      false
    rescue Errno::ESRCH
      true
    end

    it 'refuses a second one' do
      expect(run('dude+ls').code).to eq '409'
    end

    it 'serves the page while the command never ends' do
      expect(ask('GET', '/matrix.html', mine).code).to eq '200'
    end

    it 'stops it when the reader closes the page' do
      pid = File.read(mark).to_i
      @reader.close
      Timeout.timeout(10) { sleep 0.05 until gone?(pid) }
    end

    it 'stops it when the guide stops' do
      pid = File.read(mark).to_i
      server.stop
      Timeout.timeout(10) { sleep 0.05 until gone?(pid) }
    end
  end
end
