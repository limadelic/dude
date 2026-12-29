require_relative '../../../spec_helper'
require 'dude/shell'
require 'dude/status_line/spend/anthropic_token'

module Dude
  module StatusLine
    module Spend
      describe AnthropicToken do
        let(:status) { Object.new }
        let(:home) { File.expand_path('~/.claude/.credentials.json') }
        let(:path) { home }
        let(:keychain) do
          [
            'security', 'find-generic-password', '-s',
            'Claude Code-credentials', '-w'
          ]
        end
        let(:token) { described_class.fetch }
        let(:json) do
          JSON.generate('claudeAiOauth' => { 'accessToken' => 'file_token' })
        end
        let(:keychain_out) do
          JSON.generate('claudeAiOauth' => { 'accessToken' => 'key_token' })
        end

        def key_fails
          stub(status).success? { false }
          stub(Shell).capture3(*keychain) { ['', '', status] }
        end

        def key_gives(out)
          stub(status).success? { true }
          mock(Shell).capture3(*keychain) { [out, '', status] }
        end

        describe '#fetch' do
          context 'with a credentials file' do
            before { stub(Files).read(path) { json } }

            it('the credentials file token') do
              expect(token).to eq 'file_token'
            end
          end

          context 'with a file that raises Interrupt' do
            before { stub(Files).read(path) { raise Interrupt } }

            it('file raises Interrupt') do
              expect { token }.to raise_error(Interrupt)
            end
          end

          context 'with no file' do
            before { mock(Files).read(path) { raise Files::Gone } }

            context 'with a failed keychain' do
              before { key_fails }

              it('a failed keychain gives no token') { expect(token).to eq '' }
            end

            context 'with no keychain program' do
              before { stub(Shell).capture3(*keychain) { nil } }

              it('no keychain program gives no token') do
                expect(token).to eq ''
              end
            end

            context 'with a failed keychain that prints a token' do
              before do
                stub(status).success? { false }
                stub(Shell).capture3(*keychain) { [keychain_out, '', status] }
              end

              it('a keychain that prints, then fails') do
                expect(token).to eq ''
              end
            end

            context 'with a keychain token' do
              before { key_gives(keychain_out) }

              it('keychain token is returned') do
                expect(token).to eq 'key_token'
              end
            end

            context 'with a keychain of no token' do
              before { key_gives(JSON.generate({})) }

              it('a keychain of no token') { expect(token).to eq '' }
            end

            context 'with a keychain that is not JSON' do
              before { key_gives('invalid json {{{') }

              it('a keychain that is not JSON') { expect(token).to eq '' }
            end

            context 'with an Interrupt from the keychain' do
              before { stub(Shell).capture3(*keychain) { raise Interrupt } }

              it('keychain Interrupt') do
                expect { token }.to raise_error(Interrupt)
              end
            end
          end

          {
            'a file that is not JSON' => 'invalid json {{{',
            'a file of no token' => '{}'
          }.each do |name, text|
            context "with #{name}" do
              before { stub(Files).read(path) { text } }

              context 'with a failed keychain' do
                before { key_fails }

                it('bad file, failed keychain') { expect(token).to eq '' }
              end

              context 'with a keychain token' do
                before { key_gives(keychain_out) }

                it('bad file, keychain token') do
                  expect(token).to eq 'key_token'
                end
              end
            end
          end
        end

        describe '.fetch' do
          context 'with the credentials file of the home' do
            before do
              mock(Files).read(home) { json }
              stub(Shell).capture3 { ['', '', status] }
            end

            it('home folder file token') { expect(token).to eq 'file_token' }
          end

          context 'with no file and a keychain token' do
            before do
              mock(Files).read(home) { raise Files::Gone }
              stub(status).success? { true }
              mock(Shell).capture3(*keychain) do
                [keychain_out, '', status]
              end
            end

            it('no file, keychain token') { expect(token).to eq 'key_token' }
          end
        end
      end
    end
  end
end
