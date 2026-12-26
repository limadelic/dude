require 'json'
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
  let(:pid) { "#{folder}/pid" }
  let(:keys) { "#{folder}/keys" }
  let(:asked) do
    JSON.parse(ask('POST', '/run', mine, 'line=dude+yolo&rows=24&cols=80').body)
  end
  let(:form) { "line=dude+yolo&rows=24&cols=80&code=#{asked.fetch('code')}" }
  let(:script) do
    "File.write('#{pid}', $$.to_s); print 'up'; $stdout.flush; " \
      "File.write('#{keys}', $stdin.gets.to_s); sleep"
  end

  before do
    url
    stub_const('Dude::Guide::Run::DUDE', [*child, script])
    @thread = Thread.new { server.call }
    @thread.report_on_exception = false
  end

  after do
    server.stop
    @thread.join
    @reader&.close
  rescue IOError
    nil
  end

  def child = ['env', '-u', 'RUBYOPT', '-u', 'RUBYLIB', RbConfig.ruby, '-e']

  def ask(verb, path, headers = {}, body = nil)
    Net::HTTP.start('127.0.0.1', url.port) do |http|
      http.send_request(verb, path, body, headers)
    end
  end

  def gone?(id)
    Process.kill(0, id)
    false
  rescue Errno::ESRCH
    true
  end

  def open_run
    @reader = TCPSocket.new('127.0.0.1', url.port)
    @reader.write(
      "POST /run HTTP/1.1\r\nHost: 127.0.0.1:#{url.port}\r\n",
      "Origin: #{site}\r\nCookie: #{cookie}\r\n",
      "Content-Length: #{form.size}\r\n\r\n", form
    )
  end

  def run_line
    line = nil
    Timeout.timeout(10) do
      line = @reader.gets until line.to_s.start_with?('Run:')
    end
    line
  end

  def start
    open_run
    line = run_line
    Timeout.timeout(10) { nil until @reader.gets.to_s.include?('up') }
    line.split(': ').last.strip
  end

  context 'with no live program' do
    it 'refuses keys and size and starts nothing' do
      codes = %w[/keys /size].map do |path|
        ask('POST', path, mine, 'run=x&keys=a&rows=30&cols=90').code
      end
      expect(codes).to all eq '410'
      expect(File.exist?(pid)).to be false
    end

    it 'refuses keys and size with no cookie or a wrong origin' do
      bad = [
        { 'Origin' => site }, { 'Cookie' => cookie },
        mine.merge('Origin' => 'http://evil.example')
      ]
      codes = %w[/keys /size].product(bad).map do |path, headers|
        ask('POST', path, headers, 'run=x&keys=a&rows=30&cols=90').code
      end
      expect(codes).to all eq '403'
    end

    it 'stops nothing and stops twice when none runs' do
      expect { server.stop }.not_to raise_error
      expect { server.stop }.not_to raise_error
    end
  end

  context 'when dude yolo runs' do
    let!(:id) { start }

    it 'types the keys into the program as they are' do
      res = ask('POST', '/keys', mine, "run=#{id}&keys=hi%0A")
      expect(res.code).to eq '204'
      Timeout.timeout(10) { sleep 0.05 until File.exist?(keys) }
      expect(File.read(keys)).to eq "hi\n"
    end

    it 'sizes the program and refuses a size that is not 1 to 500' do
      expect(ask('POST', '/size', mine, "run=#{id}&rows=30&cols=90").code)
        .to eq '204'
      expect(ask('POST', '/size', mine, "run=#{id}&rows=0&cols=90").code)
        .to eq '400'
    end

    it 'refuses keys with a run id that is not this one' do
      expect(ask('POST', '/keys', mine, 'run=other&keys=a').code).to eq '410'
    end

    it 'refuses a second dude yolo while it lives' do
      expect(ask('POST', '/run', mine, form).code).to eq '409'
    end

    it 'refuses keys over the body limit' do
      body = "run=#{id}&keys=#{'a' * 65_537}"
      expect(ask('POST', '/keys', mine, body).code).to eq '413'
    end

    it 'stops the program when the reader leaves the page' do
      process = File.read(pid).to_i
      @reader.close
      Timeout.timeout(10) { sleep 0.05 until gone?(process) }
    end

    it 'stops the program when the guide stops' do
      process = File.read(pid).to_i
      server.stop
      Timeout.timeout(10) { sleep 0.05 until gone?(process) }
    end
  end
end
