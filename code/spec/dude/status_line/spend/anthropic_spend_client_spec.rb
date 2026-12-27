require_relative '../../../spec_helper'
require 'dude/status_line/spend/anthropic_spend_client'

describe Dude::StatusLine::Spend::AnthropicSpendClient, '#fetch' do
  include RR::DSL

  let(:http) { Object.new }
  let(:port) { stub(http) }
  let(:body) { { 'extra_usage' => usage } }
  let(:usage) { { 'used_credits' => 5000 } }
  let(:text) { JSON.generate(body) }
  let(:reply) { text }
  let(:url) { 'https://api.example.test/usage' }
  let(:headers) do
    {
      'Authorization' => 'Bearer test_token',
      'anthropic-version' => '2023-06-01',
      'Content-Type' => 'application/json',
      'User-Agent' => 'claude-code/latest'
    }
  end
  let(:sut) { described_class.new('test_token', url, http) }
  let(:result) { sut.fetch }

  before { port.get(URI(url), headers) { reply } }

  context 'when no url is given' do
    let(:sut) { described_class.new('test_token', nil, http) }
    let(:default) { 'https://api.anthropic.com/api/oauth/usage' }

    before { mock(http).get(URI(default), headers) { text } }

    it('asks the api of anthropic') { expect(result[:spend]).to eq 50.0 }
  end

  describe 'the user agent' do
    let(:headers) { hash_including('User-Agent' => 'claude-code/latest') }

    it('is claude code') { expect(result[:spend]).to eq 50.0 }
  end

  describe 'the spend' do
    it 'is in dollars' do
      expect(result[:spend]).to eq 50.0
    end

    context 'when the activity server replies' do
      let(:body) do
        {
          'results' => [{ 'metrics' => { 'spend' => 12.5 } }],
          'extra_usage' => { 'used_credits' => 5000, 'monthly_limit' => 25_000 }
        }
      end

      it 'comes from its metrics' do
        expect(result).to eq(spend: 12.5, limit: 250.0)
      end
    end

    context 'when used_credits is 0' do
      let(:usage) { { 'used_credits' => 0 } }

      it('is 0') { expect(result).to eq(spend: 0.0, limit: nil) }
    end
  end

  describe 'the limit' do
    context 'when monthly_limit is set' do
      let(:usage) { { 'used_credits' => 5000, 'monthly_limit' => 25_000 } }

      it('is in dollars') { expect(result[:limit]).to eq 250.0 }
    end

    context 'when monthly_limit is 0' do
      let(:usage) { { 'used_credits' => 5000, 'monthly_limit' => 0 } }

      it('is 0') { expect(result[:limit]).to eq 0 }
    end

    context 'when monthly_limit is null' do
      let(:usage) { { 'used_credits' => 5000, 'monthly_limit' => nil } }

      it('is empty') { expect(result).to eq(spend: 50.0, limit: nil) }
    end

    context 'when monthly_limit is missing' do
      it('is empty') { expect(result).to eq(spend: 50.0, limit: nil) }
    end

    context 'when extra_usage is missing' do
      let(:body) { { 'results' => [{ 'metrics' => { 'spend' => 12.5 } }] } }

      it('is empty') { expect(result).to eq(spend: 12.5, limit: nil) }
    end
  end

  describe 'no value' do
    let(:port) { mock(http) }

    context 'when extra_usage is missing' do
      let(:body) { { 'data' => 'something' } }

      it('returns nil') { expect(result).to be_nil }
    end

    context 'when the reply is empty' do
      let(:body) { {} }

      it('returns nil') { expect(result).to be_nil }
    end

    context 'when used_credits is missing' do
      let(:usage) { { 'other_field' => 100 } }

      it('returns nil') { expect(result).to be_nil }
    end

    context 'when the reply is null' do
      let(:body) { nil }

      it('returns nil') { expect(result).to be_nil }
    end

    context 'when the reply is not JSON' do
      let(:text) { 'not json' }

      it('returns nil') { expect(result).to be_nil }
    end

    context 'when the reply is not a success' do
      let(:text) { nil }

      it('returns nil') { expect(result).to be_nil }
    end

    context 'when the network fails' do
      let(:reply) { raise 'network error' }

      it('returns nil') { expect(result).to be_nil }
    end
  end

  context 'when the url is broken' do
    let(:sut) { described_class.new('test_token', 'http://[', http) }

    it('returns nil') { expect(result).to be_nil }
  end

  context 'when the url is not http' do
    let(:url) { 'ftp://localhost/' }

    it('returns nil') { expect(result).to be_nil }
  end

  describe 'plain http' do
    context 'with a host that is not loopback' do
      let(:url) { 'http://api.example.test/' }

      it('returns nil') { expect(result).to be_nil }
    end

    context 'with loopback' do
      let(:url) { 'http://127.0.0.1:1/' }

      it('returns the spend') { expect(result[:spend]).to eq 50.0 }
    end

    context 'with localhost' do
      let(:url) { 'http://localhost:1/' }

      it('returns the spend') { expect(result[:spend]).to eq 50.0 }
    end

    context 'with ipv6 loopback' do
      let(:url) { 'http://[::1]:8080/' }

      it('returns the spend') { expect(result[:spend]).to eq 50.0 }
    end
  end
end
