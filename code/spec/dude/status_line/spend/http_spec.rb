require_relative '../../../spec_helper'
require 'dude/status_line/spend/http'

describe Dude::StatusLine::Spend::Http do
  include RR::DSL

  let(:sut) { described_class.new }
  let(:uri) { URI('https://api.example.test/usage') }
  let(:headers) { { 'X-Token' => 'abc' } }
  let(:status) { '200 OK' }
  let(:head) { "HTTP/1.1 #{status}\r\nContent-Length: 5\r\n\r\n" }
  let(:wire) { Net::BufferedIO.new(StringIO.new("#{head}hello")) }
  let(:reply) do
    Net::HTTPResponse.read_new(wire).tap do |reply|
      reply.reading_body(wire, true) { reply.body }
    end
  end

  describe '#get' do
    let(:sut) { described_class.new(net) }
    let(:net) { Object.new }
    let(:session) { Object.new }
    let(:sent) { satisfy { |it| [it.path, it['X-Token']] == %w[/usage abc] } }

    before do
      stub(net).new('api.example.test', 443) { session }
      stub(session).use_ssl = true
      stub(session).request(sent) { reply }
    end

    it('sends the request') { expect(sut.get(uri, headers)).to eq 'hello' }
  end

  describe '#request' do
    let(:request) { sut.request(uri, headers) }

    it('is a get') { expect(request).to be_a Net::HTTP::Get }
    it('asks for the path') { expect(request.path).to eq '/usage' }
    it('carries the headers') { expect(request['X-Token']).to eq 'abc' }
  end

  describe '#session' do
    let(:session) { sut.session(URI(url)) }

    context 'with https' do
      let(:url) { 'https://api.example.test/' }

      it('uses ssl') { expect(session.use_ssl?).to be true }
    end

    context 'with http' do
      let(:url) { 'http://127.0.0.1:1/' }

      it('uses no ssl') { expect(session.use_ssl?).to be false }
    end

    context 'with an ipv6 address' do
      let(:url) { 'http://[::1]:8080/' }

      it('drops the brackets') { expect(session.address).to eq '::1' }
      it('keeps the port') { expect(session.port).to eq 8080 }
      it('uses no ssl') { expect(session.use_ssl?).to be false }
    end
  end

  describe '#text' do
    context 'when the reply is a success' do
      it('is the body') { expect(sut.text(reply)).to eq 'hello' }
    end

    context 'when the reply is a refusal' do
      let(:status) { '401 Unauthorized' }

      it('is empty') { expect(sut.text(reply)).to be_nil }
    end
  end
end
