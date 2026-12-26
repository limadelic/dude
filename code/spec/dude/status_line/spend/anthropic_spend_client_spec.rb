require_relative '../../../spec_helper'
require 'dude/status_line/spend/anthropic_spend_client'

describe Dude::StatusLine::Spend::AnthropicSpendClient do
  include RR::DSL
  let(:http_mock) { Object.new }
  let(:response_mock) { Net::HTTPOK.new('1.1', '200', 'OK') }
  let(:http_factory) { proc { http_mock } }
  let(:sut) { described_class.new(token, http_factory) }
  let(:token) { 'test_token' }

  before do
    stub(http_mock).request(anything) { response_mock }
  end

  def reply(body)
    stub(response_mock).body { JSON.generate(body) }
  end

  def ipv6_server
    TCPServer.new('::1', 0)
  rescue SystemCallError
    nil
  end

  def answer(conn, body)
    conn.gets("\r\n\r\n")
    head = "HTTP/1.1 200 OK\r\nContent-Length: #{body.bytesize}\r\n\r\n"
    conn.write(head + body)
    conn.close
  end

  describe '#fetch' do
    it 'sets User-Agent header' do
      verify = proc do |req|
        expect(req['User-Agent']).to eq('claude-code/latest')
        response_mock
      end
      stub(http_mock).request { |req| verify.call(req) }
      reply('extra_usage' => { 'used_credits' => 5000 })

      sut.fetch
    end

    it 'returns spend in dollars from API response' do
      reply('extra_usage' => { 'used_credits' => 5000 })

      expect(sut.fetch[:spend]).to eq(50.0)
    end

    it 'returns the monthly limit in dollars from the same reply' do
      reply(
        'extra_usage' => { 'used_credits' => 5000, 'monthly_limit' => 25_000 }
      )

      expect(sut.fetch[:limit]).to eq(250.0)
    end

    it 'returns spend from the activity server reply' do
      reply(
        'results' => [{ 'metrics' => { 'spend' => 12.5 } }],
        'extra_usage' => { 'monthly_limit' => 25_000 }
      )

      expect(sut.fetch).to eq(spend: 12.5, limit: 250.0)
    end

    it 'returns no value when extra_usage missing' do
      reply('data' => 'something')

      expect(sut.fetch).to be_nil
    end

    it 'returns no value when the reply is empty' do
      reply({})

      expect(sut.fetch).to be_nil
    end

    it 'returns no value when used_credits missing' do
      reply('extra_usage' => { 'other_field' => 100 })

      expect(sut.fetch).to be_nil
    end

    it 'returns no value when the reply is null' do
      reply(nil)

      expect(sut.fetch).to be_nil
    end

    it 'returns 0 spend when used_credits is 0' do
      reply('extra_usage' => { 'used_credits' => 0 })

      expect(sut.fetch).to eq(spend: 0.0, limit: nil)
    end

    it 'returns no limit when monthly_limit is null' do
      reply('extra_usage' => { 'used_credits' => 5000, 'monthly_limit' => nil })

      expect(sut.fetch[:limit]).to be_nil
    end

    it 'returns no limit when monthly_limit is missing' do
      reply('extra_usage' => { 'used_credits' => 5000 })

      expect(sut.fetch[:limit]).to be_nil
    end

    it 'returns no limit when the reply has no extra_usage' do
      reply('results' => [{ 'metrics' => { 'spend' => 12.5 } }])

      expect(sut.fetch).to eq(spend: 12.5, limit: nil)
    end

    it 'returns a limit of 0 when monthly_limit is 0' do
      reply('extra_usage' => { 'used_credits' => 5000, 'monthly_limit' => 0 })

      expect(sut.fetch[:limit]).to eq(0)
    end

    it 'returns no value when API call fails' do
      stub(http_mock).request { raise StandardError, 'network error' }

      expect(sut.fetch).to be_nil
    end

    it 'returns no value when the reply is not a success' do
      unauthorized = Net::HTTPUnauthorized.new('1.1', '401', 'Unauthorized')
      stub(http_mock).request(anything) { unauthorized }
      stub(unauthorized).body { JSON.generate('error' => 'denied') }

      expect(sut.fetch).to be_nil
    end

    it 'returns no value when the reply is not JSON' do
      stub(response_mock).body { 'not json' }

      expect(sut.fetch).to be_nil
    end

    it 'makes no request to a plain http host that is not loopback' do
      calls = []
      factory = proc { |uri| calls << uri && http_mock }
      url = 'http://api.example.test/'
      reply('extra_usage' => { 'used_credits' => 5000 })

      expect(described_class.new(token, factory, url).fetch).to be_nil
      expect(calls).to be_empty
    end

    it 'makes a request to plain http on loopback' do
      client = described_class.new(token, http_factory, 'http://127.0.0.1:1/')
      reply('extra_usage' => { 'used_credits' => 5000 })

      expect(client.fetch[:spend]).to eq(50.0)
    end

    it 'reaches a plain http server on ipv6 loopback' do
      server = ipv6_server
      skip 'no ipv6 loopback' unless server
      body = JSON.generate('extra_usage' => { 'used_credits' => 1250 })
      serve = Thread.new { answer(server.accept, body) }
      url = "http://[::1]:#{server.addr[1]}/"
      client = described_class.new(token, nil, url)

      expect(client.fetch[:spend]).to eq(12.5)
    ensure
      serve&.kill
      server&.close
    end
  end

  describe 'default http factory' do
    it 'uses ssl for https' do
      http = described_class.new(token).send(
        :default_http_factory, URI('https://api.example.test/')
      )

      expect(http.use_ssl?).to eq(true)
    end

    it 'skips ssl for http' do
      http = described_class.new(token).send(
        :default_http_factory, URI('http://127.0.0.1:1/')
      )

      expect(http.use_ssl?).to eq(false)
    end
  end
end
