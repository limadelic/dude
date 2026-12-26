require 'socket'
require 'zlib'
require 'tmpdir'
require 'dude/guide/download'
require 'dude/guide/saved'

RSpec.describe Dude::Guide::Download do
  let(:asked) { [] }
  let!(:server) { TCPServer.new('127.0.0.1', 0) }
  let(:base) { URI("http://127.0.0.1:#{server.addr[1]}/matrix.html") }
  let(:target) { TCPServer.new('127.0.0.1', 0) }
  let(:closed) do
    listen = TCPServer.new('127.0.0.1', 0)
    port = listen.addr[1]
    listen.close
    port
  end

  after do
    server.close unless server.closed?
    target.close unless target.closed?
  end

  def html = "Content-Type: text/html\r\n"

  def gzip = "#{html}Content-Encoding: gzip\r\n"

  def reply(status, head = '', body = '')
    "HTTP/1.1 #{status}\r\n#{head}Connection: close\r\n\r\n#{body}"
  end

  def serve(*replies)
    Thread.new do
      replies.each { |out| answer(out) }
    rescue IOError, SystemCallError
      nil
    end
  end

  def answer(out)
    socket = server.accept
    asked << read_head(socket)
    socket.write out if out
    socket.close
  end

  def read_head(socket)
    head = []
    while (line = socket.gets) && line != "\r\n"
      head << line
    end
    head
  end

  def fetch(out, etag = nil, limit = 5)
    thread = serve(out)
    result = described_class.new(etag, base, limit).call
    thread.join
    result
  end

  it 'fetches the page with its etag' do
    out = reply('200 OK', "#{html}ETag: \"abc\"\r\n", '<p>hi</p>')
    expect(fetch(out)).to eq described_class::Page.new('<p>hi</p>', '"abc"')
  end

  it 'returns the page as UTF-8' do
    page = fetch(reply('200 OK', html, '<p>é</p>'))
    expect(page.text.encoding).to eq Encoding::UTF_8
  end

  it 'says not changed on 304' do
    expect(fetch(reply('304 Not Modified'), '"abc"')).to eq :not_changed
  end

  it 'sends the etag as If-None-Match' do
    fetch(reply('304 Not Modified'), '"abc"')
    expect(asked.first).to include("If-None-Match: \"abc\"\r\n")
  end

  it 'sends a plain User-Agent and no cookie' do
    fetch(reply('304 Not Modified'))
    expect(asked.first).to include("User-Agent: dude\r\n")
    expect(asked.first.join).not_to match(/^Cookie:/i)
  end

  it 'says bad on redirect to another host' do
    out = reply('302 Found', "Location: http://127.0.0.1:#{target.addr[1]}/x\r\n")
    expect(fetch(out)).to eq :bad
    expect(IO.select([target], nil, nil, 0)).to be_nil
  end

  it 'says bad on redirect to the same host without a second request' do
    out = reply('302 Found', "Location: #{base}\r\n")
    expect(fetch(out)).to eq :bad
    expect(asked.size).to eq 1
  end

  it 'says bad on 404' do
    expect(fetch(reply('404 Not Found', html, 'no'))).to eq :bad
  end

  it 'says bad on 500' do
    expect(fetch(reply('500 Internal Server Error'))).to eq :bad
  end

  it 'says bad over 10 MB without Content-Length' do
    big = 'x' * (11 * 1024 * 1024)
    expect(fetch(reply('200 OK', html, big))).to eq :bad
  end

  it 'says bad over 10 MB unpacked from gzip' do
    big = Zlib.gzip('x' * (11 * 1024 * 1024))
    expect(fetch(reply('200 OK', gzip, big))).to eq :bad
  end

  it 'says bad on a broken gzip body' do
    expect(fetch(reply('200 OK', gzip, 'not gzip'))).to eq :bad
  end

  it 'says bad on a cut gzip body with its full Content-Length' do
    full = Zlib.gzip('x' * 5000)
    body = full.byteslice(0, full.bytesize / 2)
    out = reply('200 OK', "#{gzip}Content-Length: #{body.bytesize}\r\n", body)
    expect(fetch(out)).to eq :bad
  end

  it 'asks for identity bytes, so the body is not unpacked' do
    fetch(reply('304 Not Modified'))
    expect(asked.first).to include("Accept-Encoding: identity\r\n")
  end

  it 'says net on a slow drip past the time limit' do
    thread = Thread.new do
      socket = server.accept
      read_head(socket)
      socket.write "HTTP/1.1 200 OK\r\n#{html}\r\n"
      100.times { socket.write '.'; sleep 0.05 }
    rescue IOError, SystemCallError
      nil
    end
    expect(described_class.new(nil, base, 0.3).call).to eq :net
    thread.kill
  end

  [
    [Net::ProtocolError, :bad], [Net::HTTPHeaderSyntaxError, :bad],
    [IOError, :net]
  ].each do |error, cause|
    it "says #{cause} on #{error}" do
      allow(Net::HTTP).to receive(:new).and_raise(error)
      expect(described_class.new(nil, base).call).to eq cause
    end
  end

  it 'says net when the connection is cut' do
    thread = serve(nil, reply('200 OK', html, 'hi'))
    expect(described_class.new(nil, base).call).to eq :net
    expect(asked.size).to eq 1
    thread.kill
  end

  it 'says net when the body is cut short of Content-Length' do
    out = reply('200 OK', "#{html}Content-Length: 100\r\n", 'hi')
    expect(fetch(out)).to eq :net
  end

  it 'says net when a chunked body has no last chunk' do
    head = "#{html}Transfer-Encoding: chunked\r\n"
    out = reply('200 OK', head, "2\r\nhi\r\n")
    expect(fetch(out)).to eq :net
  end

  it 'says bad on the wrong type' do
    out = reply('200 OK', "Content-Type: text/plain\r\n", 'hi')
    expect(fetch(out)).to eq :bad
  end

  it 'says bad on bad bytes' do
    expect(fetch(reply('200 OK', html, "\xff\xfe".b))).to eq :bad
  end

  it 'says net on a broken CA store' do
    allow(Net::HTTP).to receive(:new).and_raise(OpenSSL::X509::StoreError)
    expect(described_class.new(nil, base).call).to eq :net
  end

  it 'says bad on a saved etag with a line break' do
    Dir.mktmpdir do |dir|
      path = File.join(dir, 'guide.json')
      File.write(path, JSON.generate(text: '<p>hi</p>', etag: "a\nb", at: 1))
      copy = Dude::Guide::Saved.new(path).read
      expect(described_class.new(copy.etag, base).call).to eq :bad
    end
  end

  it 'says net with no connection' do
    url = URI("http://127.0.0.1:#{closed}/matrix.html")
    expect(described_class.new(nil, url).call).to eq :net
  end

  it 'is https to xvcd.org with the certificate checked' do
    url = described_class::URL
    expect([url.scheme, url.host]).to eq ['https', 'xvcd.org']
    http = described_class.new.send(:http)
    expect(http.verify_mode).to eq OpenSSL::SSL::VERIFY_PEER
  end
end
