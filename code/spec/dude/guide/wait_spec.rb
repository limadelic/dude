require 'net/http'
require 'rbconfig'
require 'timeout'
require 'tmpdir'
require 'dude/guide/server'
require_relative '../../support/made_up_pages'
require_relative '../../support/made_up_roster'

RSpec.describe Dude::Guide::Server do
  include_context 'made-up roster'
  include MadeUpPages

  let(:folder) { Dir.mktmpdir }
  let(:mark) { "#{folder}/pid" }
  let(:page) { made_up_pages }
  let(:parts) { Struct.new(:call).new(nil) }
  let(:server) { described_class.new(Dude::Guide::Pages.new(page), parts) }
  let(:url) { URI(server.url) }
  let(:site) { "http://127.0.0.1:#{url.port}" }
  let(:cookie) { Net::HTTP.get_response(url)['Set-Cookie'].to_s[/\A[^;]+/] }
  let(:mine) { { 'Cookie' => cookie, 'Origin' => site } }
  let(:form) { 'line=dude+ls&rows=24&cols=80' }

  before do
    stub_const('Dude::Guide::Run::DUDE', [*child, script])
    url
    @thread = Thread.new { server.call }
    @thread.report_on_exception = false
    @reader = TCPSocket.new('127.0.0.1', url.port)
    @reader.write(
      "POST /run HTTP/1.1\r\nHost: 127.0.0.1:#{url.port}\r\n",
      "Origin: #{site}\r\nCookie: #{cookie}\r\n",
      "Content-Length: #{form.size}\r\n\r\n", form
    )
    Timeout.timeout(10) { nil until @reader.gets.include?('up') }
  end

  after do
    @reader.close
    server.stop
    @thread.join
  rescue IOError
    nil
  end

  def child
    [
      'env', '-u', 'RUBYOPT', '-u', 'RUBYLIB', RbConfig.ruby, '--disable-gems',
      '-e'
    ]
  end

  def script
    "File.write('#{mark}', $$.to_s); print 'up'; $stdout.flush; " \
      "exec 'sh', '-c', 'exec >/dev/null 2>&1 </dev/null; sleep 1000'"
  end

  def ask(verb, path, headers = {})
    Net::HTTP.start('127.0.0.1', url.port) do |http|
      http.send_request(verb, path, nil, headers)
    end
  end

  def pid = Integer(File.read(mark))

  def gone?
    Process.kill(0, pid)
    false
  rescue Errno::ESRCH
    true
  end

  it 'answers another request while the run waits' do
    answer = Timeout.timeout(1) { ask('GET', '/matrix.html', mine) }
    expect(answer.code).to eq '200'
  end

  it 'ends the run at once when the guide stops' do
    server.stop
    Timeout.timeout(2) { @reader.read }
    Timeout.timeout(2) { sleep 0.05 until gone? }
  end

  it 'ends the run when the reader closes the page' do
    @reader.close
    Timeout.timeout(2) { sleep 0.05 until gone? }
  end
end
