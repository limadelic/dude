require 'stringio'
require 'dude/guide/request'

RSpec.describe Dude::Guide::Request do
  def request(text) = described_class.new(StringIO.new(text))

  def status_of(text)
    request(text).form
    nil
  rescue Dude::Guide::Reject => e
    e.status
  end

  def post(length, body = 'line=dude+ls')
    "POST /run HTTP/1.1\r\nHost: 127.0.0.1\r\n" \
      "Content-Length: #{length}\r\n\r\n#{body}"
  end

  it 'reads the verb, the path, the query and the headers' do
    asked = request("GET /a?x=1 HTTP/1.1\r\nHost: 127.0.0.1:9\r\n\r\n")
    expect([asked.verb, asked.path]).to eq %w[GET /a]
    expect(asked.query).to eq 'x' => '1'
    expect(asked['host']).to eq '127.0.0.1:9'
  end

  it 'reads a form of the right length' do
    expect(request(post(12)).form).to eq 'line' => 'dude ls'
  end

  it 'refuses a body with a bad length' do
    expect(status_of(post('-1'))).to eq 413
    expect(status_of(post('text'))).to eq 411
    expect(status_of(post(5000, 'x'))).to eq 413
  end

  it 'refuses a body that is shorter than its length' do
    expect(status_of(post(40))).to eq 400
  end

  it 'refuses a transfer encoding' do
    text = "POST /run HTTP/1.1\r\nTransfer-Encoding: chunked\r\n\r\n"
    expect(status_of(text)).to eq 400
  end

  it 'refuses a head with too many lines' do
    lines = (1..101).map { |n| "X-#{n}: 1\r\n" }.join
    expect { request("GET / HTTP/1.1\r\n#{lines}\r\n") }
      .to raise_error(Dude::Guide::Reject) { |e| expect(e.status).to eq 431 }
  end

  it 'refuses a head that is too long' do
    long = "GET / HTTP/1.1\r\nX-Long: #{'a' * 20_000}\r\n\r\n"
    expect { request(long) }
      .to raise_error(Dude::Guide::Reject) { |e| expect(e.status).to eq 431 }
  end

  it 'refuses a head that never ends' do
    expect { request('GET / HTTP/1.1') }
      .to raise_error(Dude::Guide::Reject) { |e| expect(e.status).to eq 400 }
  end
end
