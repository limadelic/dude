require 'stringio'
require 'dude/guide/reply'

RSpec.describe Dude::Guide::Reply do
  let(:io) { StringIO.new }
  let(:reply) { described_class.new(io) }

  it 'writes the status, the length in bytes and the safety headers' do
    reply.send(200, 'héllo')
    expect(io.string).to start_with "HTTP/1.1 200 OK\r\n"
    expect(io.string).to include 'Content-Length: 6'
    expect(io.string).to include 'X-Content-Type-Options: nosniff'
    expect(io.string).to include "Content-Security-Policy: default-src 'self'"
    expect(io.string).to end_with "\r\n\r\nhéllo"
  end

  it 'refuses a header value with a line break' do
    expect { reply.send(200, '', 'X-Bad' => "a\r\nSet-Cookie: x") }
      .to raise_error(ArgumentError)
    expect(io.string).to be_empty
  end
end
