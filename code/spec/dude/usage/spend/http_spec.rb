require_relative '../../../spec_helper'
require 'dude/usage/spend/http'
require 'dude/usage/spend/client'

module Dude
  module Usage
    module Spend
      describe Http do
        let(:sut) { described_class.new }
        let(:host) { 'api.example.test' }
        let(:uri) { URI("https://#{host}/usage") }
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
          let(:asked) { [] }
          let(:request) { asked.first }

          before do
            stub(net).new('api.example.test', 443) { session }
            stub(session).use_ssl = true
            stub(session).request(anything) do |it|
              asked << it
              reply
            end
          end

          it 'sends the request' do
            expect(sut.get(uri, headers)).to eq 'hello'
          end

          context 'when it sends' do
            before { sut.get(uri, headers) }

            it('is a get') { expect(request).to be_a Net::HTTP::Get }
            it('asks for the path') { expect(request.path).to eq '/usage' }
            it('carries the headers') { expect(request['X-Token']).to eq 'abc' }
          end
        end

        describe '#session' do
          let(:session) { sut.session(uri) }

          it('uses ssl') { expect(session.use_ssl?).to be true }
          it('uses the host') { expect(session.address).to eq host }
          it('uses port 443') { expect(session.port).to eq 443 }
        end

        describe '#text' do
          context 'when the reply is a success' do
            it('is the body') { expect(sut.text(reply)).to eq 'hello' }
          end

          context 'when the reply is a refusal' do
            let(:status) { '401 Unauthorized' }

            it('is nil') { expect(sut.text(reply)).to be_nil }
          end
        end
      end
    end
  end
end
