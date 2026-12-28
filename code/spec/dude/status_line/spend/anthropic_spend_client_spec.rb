require_relative '../../../spec_helper'
require 'dude/status_line/spend/anthropic_spend_client'

module Dude
  module StatusLine
    module Spend
      class AnthropicSpendClient
        describe AnthropicSpendClient, '#fetch' do
          let(:http) { Object.new }
          let(:port) { stub(http) }
          let(:body) { { 'extra_usage' => usage } }
          let(:usage) { { 'used_credits' => 5000 } }
          let(:text) { JSON.generate(body) }
          let(:reply) { text }
          let(:url) { API_URL }
          let(:headers) do
            {
              'Authorization' => 'Bearer test_token',
              'anthropic-version' => '2023-06-01',
              'Content-Type' => 'application/json',
              'User-Agent' => 'claude-code/latest'
            }
          end
          let(:sut) { described_class.new('test_token') }
          let(:result) { sut.fetch }
          let(:cost_url) { 'https://api.anthropic.com/api/oauth/usage' }

          before { stub(Http).new.with_no_args { http } }
          before { port.get(URI(url), headers) { reply } }

          it('asks the usage of Anthropic') { expect(url).to eq cost_url }

          describe 'the spend' do
            it('spend is in dollars') { expect(result[:spend]).to eq 50.0 }

            context 'when the API replies' do
              let(:body) do
                {
                  'results' => [{ 'metrics' => { 'spend' => 12.5 } }],
                  'extra_usage' => {
                    'used_credits' => 5000,
                    'monthly_limit' => 25_000
                  }
                }
              end

              it('is the metric') do
                expect(result).to eq(spend: 12.5, limit: 250.0)
              end
            end

            context 'when used_credits is 0' do
              let(:usage) { { 'used_credits' => 0 } }

              it('is 0.0 spend') do
                expect(result).to eql(spend: 0.0, limit: nil)
              end
            end
          end

          describe 'the limit' do
            context 'when monthly_limit is set' do
              let(:usage) do
                { 'used_credits' => 5000, 'monthly_limit' => 25_000 }
              end

              it('limit is in dollars') { expect(result[:limit]).to eq 250.0 }
            end

            context 'when monthly_limit is 0' do
              let(:usage) { { 'used_credits' => 5000, 'monthly_limit' => 0 } }

              it('is 0.0 limit') { expect(result[:limit]).to eql 0.0 }
            end

            context 'when monthly_limit is null' do
              let(:usage) { { 'used_credits' => 5000, 'monthly_limit' => nil } }

              it('null monthly_limit') do
                expect(result).to eq(spend: 50.0, limit: nil)
              end
            end

            context 'when monthly_limit is missing' do
              it('no monthly_limit') do
                expect(result).to eq(spend: 50.0, limit: nil)
              end
            end

            context 'when extra_usage is missing' do
              let(:body) do
                { 'results' => [{ 'metrics' => { 'spend' => 12.5 } }] }
              end

              it('spend, no limit') do
                expect(result).to eq(spend: 12.5, limit: nil)
              end
            end
          end

          describe 'no value' do
            let(:port) { mock(http) }

            context 'when extra_usage is missing' do
              let(:body) { { 'data' => 'something' } }

              it('a reply of data only') { expect(result).to be_nil }
            end

            context 'when the reply is empty' do
              let(:body) { {} }

              it('an empty body') { expect(result).to be_nil }
            end

            context 'when used_credits is missing' do
              let(:usage) { { 'other_field' => 100 } }

              it('no used_credits') { expect(result).to be_nil }
            end

            context 'when the reply is null' do
              let(:body) { nil }

              it('a null body') { expect(result).to be_nil }
            end

            context 'when the reply is not JSON' do
              let(:text) { 'not json' }

              it('a reply that is not JSON') { expect(result).to be_nil }
            end

            context 'when the reply is not a success' do
              let(:text) { nil }

              it('a failed request') { expect(result).to be_nil }
            end

            context 'when the network fails' do
              let(:reply) { raise 'network error' }

              it('a network error') { expect(result).to be_nil }
            end
          end
        end
      end
    end
  end
end
