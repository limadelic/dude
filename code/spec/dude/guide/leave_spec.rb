require 'net/http'
require 'stringio'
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
  let(:form) { 'line=dude+ls&rows=24&cols=80' }
  let(:body) { "exec >/dev/null 2>&1 </dev/null; #{write_pid}; sleep 1000" }

  before do
    stub_const('Dude::Guide::Run::DUDE', [*child, script])
    url
    @thread = Thread.new { server.call }
    @thread.report_on_exception = false
    @reader = open_run
    Timeout.timeout(10) { nil until @reader.gets.include?('up') }
  end

  after do
    kill_run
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
    "print 'up'; $stdout.flush; exec 'sh', '-c', '#{body}'"
  end

  def write_pid = "echo $$ > #{folder}/tmp && mv #{folder}/tmp #{mark}"

  def open_run
    socket = TCPSocket.new('127.0.0.1', url.port)
    socket.write(
      "POST /run HTTP/1.1\r\nHost: 127.0.0.1:#{url.port}\r\n",
      "Origin: #{site}\r\nCookie: #{cookie}\r\n",
      "Content-Length: #{form.size}\r\n\r\n", form
    )
    socket
  end

  def wait_for_mark = Timeout.timeout(5) { sleep 0.05 until File.exist?(mark) }

  def pid = File.read(mark).to_i

  def gone?
    Process.kill(0, pid)
    false
  rescue Errno::ESRCH
    true
  end

  def kill_run
    return unless File.exist?(mark)

    Process.kill('KILL', -pid)
  rescue Errno::ESRCH
    nil
  end

  it 'ends the run when it closes its terminal and the reader leaves' do
    wait_for_mark
    sleep 0.3
    @reader.close
    Timeout.timeout(2) { sleep 0.05 until gone? }
  end

  it 'gives the next run a 200 once the reader has left' do
    wait_for_mark
    sleep 0.3
    @reader.close
    Timeout.timeout(2) { sleep 0.05 until gone? }
    again = open_run
    expect(again.gets).to include(' 200 ')
    again.close
  end

  context 'when the reader leaves before the program closes its terminal' do
    let(:body) { "#{write_pid}; sleep 1000" }

    it 'ends the run when the reader leaves' do
      wait_for_mark
      sleep 0.3
      @reader.close
      Timeout.timeout(2) { sleep 0.05 until gone? }
    end
  end

  it 'keeps the run while the reader sends bytes' do
    wait_for_mark
    sleep 0.3
    @reader.write('x')
    sleep 0.3
    expect(gone?).to be false
  end

  it 'answers a second run with a 409 while the page stays open' do
    wait_for_mark
    sleep 0.3
    again = open_run
    expect(again.gets).to include(' 409 ')
    again.close
  end
end

RSpec.describe Dude::Guide::Prompt do
  it 'ends a run that starts while the guide stops' do
    prompt = described_class.new
    screen, screen_end = IO.pipe
    client, = IO.pipe
    run = Struct.new(:screen, :writer) do
      def stop = writer.close
      def read = nil
      def code = 0
      def id = nil
    end.new(screen, screen_end)
    entered = Queue.new
    release = Queue.new
    allow(prompt).to receive(:run) do
      entered << true
      release.pop
      run
    end
    form = { 'line' => 'dude ls', 'rows' => '24', 'cols' => '80' }
    reply = Dude::Guide::Reply.new(StringIO.new)
    caller = Thread.new { prompt.call(form, client, reply) }
    caller.report_on_exception = false
    entered.pop
    prompt.stop
    release << true
    expect(caller.join(2)).not_to be_nil
  ensure
    caller&.kill
    [screen, screen_end, client].each { _1&.close }
  end

  it 'stops a run whose program lives on when the reader leaves' do
    prompt = described_class.new
    client, writer = IO.pipe
    screen, screen_end = IO.pipe
    screen_end.close
    entered = Queue.new
    done = Queue.new
    run = Struct.new(:screen, :entered, :done) do
      def id = nil
      def read = nil
      def stop = done << true

      def code
        entered << true
        done.pop
        0
      end
    end.new(screen, entered, done)
    allow(prompt).to receive(:run).and_return(run)
    form = { 'line' => 'dude ls', 'rows' => '24', 'cols' => '80' }
    reply = Dude::Guide::Reply.new(StringIO.new)
    caller = Thread.new { prompt.call(form, client, reply) }
    caller.report_on_exception = false
    Timeout.timeout(2) { entered.pop }
    writer.close
    expect(caller.join(2)).not_to be_nil
  ensure
    caller&.kill
    [screen, client, writer].each { _1&.close }
  end

  it 'lets the next run wait while the reader who left still ends the run' do
    prompt = described_class.new
    client, writer = IO.pipe
    screen, screen_end = IO.pipe
    screen_end.close
    stopped = Queue.new
    entered = Queue.new
    finish = Queue.new
    slow = Struct.new(:screen, :stopped, :entered, :finish) do
      def id = nil
      def read = nil
      def stop = stopped << true

      def code
        entered << true
        finish.pop
        0
      end
    end.new(screen, stopped, entered, finish)
    quick = Struct.new(:screen) do
      def id = nil
      def read = nil
      def stop = nil
      def code = 0
    end.new(screen)
    allow(prompt).to receive(:run).and_return(slow, quick)
    form = { 'line' => 'dude ls', 'rows' => '24', 'cols' => '80' }
    reply = Dude::Guide::Reply.new(StringIO.new)
    ending = Thread.new { prompt.call(form, client, reply) }
    ending.report_on_exception = false
    Timeout.timeout(2) { entered.pop }
    writer.close
    Timeout.timeout(2) { stopped.pop }
    waiting = Thread.new { prompt.call(form, client, reply) }
    waiting.report_on_exception = false
    finish << true
    expect(waiting.join(2)).not_to be_nil
  ensure
    finish&.push(true)
    [ending, waiting].each { _1&.kill }
    [screen, client, writer].each { _1&.close }
  end
end
