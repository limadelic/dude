require_relative '../../../spec_helper'
require 'dude/launch/child'
require 'dude/status_line/spend/anthropic_token'

describe Dude::StatusLine::Spend::AnthropicToken do
  include RR::DSL

  let(:path) { '/creds.json' }
  let(:file) { Object.new }
  let(:shell) { Object.new }
  let(:status) { Object.new }
  let(:sut) { described_class.new(path:, file:, shell:) }
  let(:home) { File.expand_path('~/.claude/.credentials.json') }
  let(:keychain) do
    ['security', 'find-generic-password', '-s', 'Claude Code-credentials', '-w']
  end
  let(:token) { sut.fetch }
  let(:json) do
    JSON.generate('claudeAiOauth' => { 'accessToken' => 'file_token' })
  end
  let(:keychain_out) do
    JSON.generate('claudeAiOauth' => { 'accessToken' => 'key_token' })
  end

  def key_fails
    stub(status).success? { false }
    stub(shell).capture3(*keychain) { ['', '', status] }
  end

  def key_gives(out)
    stub(status).success? { true }
    mock(shell).capture3(*keychain) { [out, '', status] }
  end

  describe '#fetch' do
    context 'with a credentials file' do
      before do
        stub(file).exist?(path) { true }
        stub(file).read(path) { json }
      end

      it('returns the file token') { expect(token).to eq 'file_token' }
    end

    context 'with a file that raises Interrupt' do
      before do
        stub(file).exist?(path) { true }
        stub(file).read(path) { raise Interrupt }
      end

      it('raises Interrupt') { expect { token }.to raise_error(Interrupt) }
    end

    context 'with no file' do
      before do
        stub(file).exist?(path) { false }
        dont_allow(file).read
      end

      context 'with a failed keychain' do
        before { key_fails }

        it('returns an empty token') { expect(token).to eq '' }
      end

      context 'with a failed keychain that prints a token' do
        before do
          stub(status).success? { false }
          stub(shell).capture3(*keychain) { [keychain_out, '', status] }
        end

        it('returns an empty token') { expect(token).to eq '' }
      end

      context 'with a keychain token' do
        before { key_gives(keychain_out) }

        it('returns the keychain token') { expect(token).to eq 'key_token' }
      end

      context 'with a keychain of no token' do
        before { key_gives(JSON.generate({})) }

        it('returns an empty token') { expect(token).to eq '' }
      end

      context 'with a keychain that is not JSON' do
        before { key_gives('invalid json {{{') }

        it('returns an empty token') { expect(token).to eq '' }
      end

      context 'with an Interrupt from the keychain' do
        before { stub(shell).capture3(*keychain) { raise Interrupt } }

        it('raises Interrupt') { expect { token }.to raise_error(Interrupt) }
      end
    end

    {
      'a file that is not JSON' => 'invalid json {{{',
      'a file of no token' => '{}'
    }.each do |name, text|
      context "with #{name}" do
        before do
          stub(file).exist?(path) { true }
          stub(file).read(path) { text }
        end

        context 'with a failed keychain' do
          before { key_fails }

          it('returns an empty token') { expect(token).to eq '' }
        end

        context 'with a keychain token' do
          before { key_gives(keychain_out) }

          it('returns the keychain token') { expect(token).to eq 'key_token' }
        end
      end
    end
  end

  describe '.fetch' do
    let(:token) { described_class.fetch }

    context 'with the credentials file of the home' do
      before do
        stub(File).exist?(home) { true }
        stub(File).read(home) { json }
        stub(Dude::Launch::Child).capture3 { ['', '', status] }
      end

      it('returns the file token') { expect(token).to eq 'file_token' }
    end

    context 'with no file and a keychain token' do
      before do
        stub(File).exist? { false }
        stub(status).success? { true }
        stub(Dude::Launch::Child).capture3 { [keychain_out, '', status] }
      end

      it('returns the keychain token') { expect(token).to eq 'key_token' }
    end
  end
end
