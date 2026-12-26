require_relative '../../../spec_helper'
require 'dude/launch/child'
require 'dude/status_line/spend/anthropic_token'
require 'open3'

describe Dude::StatusLine::Spend::AnthropicToken do
  include RR::DSL
  let(:sut) { described_class }
  let(:creds_path) { File.expand_path('~/.claude/.credentials.json') }
  let(:keychain) do
    ['security', 'find-generic-password', '-s', 'Claude Code-credentials', '-w']
  end

  describe '.fetch' do
    it 'returns token from credentials.json when present' do
      creds = { 'claudeAiOauth' => { 'accessToken' => 'test_token_123' } }
      stub(File).exist?(creds_path) { true }
      stub(File).read(creds_path) { JSON.generate(creds) }

      token = sut.fetch

      expect(token).to eq('test_token_123')
    end

    it 'returns empty string when credentials.json missing' do
      stub(File).exist?(creds_path) { false }
      failed = Object.new
      def failed.success?; false; end
      stub(Dude::Launch::Child).capture3(*keychain) { ['', '', failed] }

      token = sut.fetch

      expect(token).to eq('')
    end

    it 'returns empty string when JSON parse fails' do
      stub(File).exist?(creds_path) { true }
      stub(File).read(creds_path) { 'invalid json {{{' }
      failed = Object.new
      def failed.success?; false; end
      stub(Dude::Launch::Child).capture3(*keychain) { ['', '', failed] }

      token = sut.fetch

      expect(token).to eq('')
    end

    it 'returns empty string when accessToken missing' do
      creds = { 'claudeAiOauth' => { 'someOtherField' => 'value' } }
      stub(File).exist?(creds_path) { true }
      stub(File).read(creds_path) { JSON.generate(creds) }
      failed = Object.new
      def failed.success?; false; end
      stub(Dude::Launch::Child).capture3(*keychain) { ['', '', failed] }

      token = sut.fetch

      expect(token).to eq('')
    end

    it 'lets an Interrupt of the keychain read through' do
      stub(File).exist?(creds_path) { false }
      dont_allow(Open3).capture3
      stub(Dude::Launch::Child).capture3(*keychain) { raise Interrupt }

      expect { sut.fetch }.to raise_error(Interrupt)
    end
  end
end
