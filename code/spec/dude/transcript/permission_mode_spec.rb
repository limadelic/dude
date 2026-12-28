require 'json'
require 'stringio'
require_relative '../../spec_helper'
require_relative '../../../lib/dude/transcript/permission_mode'

module Dude
  module Transcript
    class PermissionMode
      describe PermissionMode do
        subject(:got) { described_class.new(path).call }

        let(:path) { '/log/session.jsonl' }
        let(:plain) { mode('default') }
        let(:bypass) { mode('bypassPermissions') }
        let(:cut) { '{"type":"system","permissionMode":"default","ti' }
        let(:filler) { JSON.generate('text' => 'x' * 200_000) }
        let(:pad) { 'y' * 65_470 }
        let(:big) { 'x' * 100_000 }
        let(:user) { JSON.generate('type' => 'user') }
        let(:bare) { JSON.generate('permissionMode') }
        let(:nested) do
          JSON.generate(
            'message' => { 'permissionMode' => 'bypassPermissions' }
          )
        end
        let(:quoted) do
          text = '"permissionMode":"bypassPermissions"'
          JSON.generate('type' => 'user', 'text' => text)
        end
        let(:tool_line) do
          text = '{"permissionMode":"bypassPermissions"}'
          result = { 'type' => 'tool_result', 'content' => text }
          JSON.generate('message' => { 'content' => [result] })
        end

        def mode(name)
          JSON.generate('type' => 'system', 'permissionMode' => name)
        end

        def with_chunk(size)
          old = CHUNK
          set_chunk(size)
          yield
        ensure
          set_chunk(old)
        end

        def set_chunk(size)
          described_class.send(:remove_const, :CHUNK)
          described_class.const_set(:CHUNK, size)
        end

        context 'with a file' do
          let(:text) { lines.map { "#{_1}\n" }.join }

          before do
            stub(files).open(path, 'rb') do |&block|
              block.call(StringIO.new(text))
            end
          end

          context 'with bypass last' do
            let(:lines) { [plain, bypass] }

            it('gives bypass when last') do
              expect(got).to eq('bypassPermissions')
            end
          end

          context 'with bypass first' do
            let(:lines) { [bypass, plain] }

            it('gives default when last') { expect(got).to eq('default') }
          end

          context 'with the key in a message text' do
            let(:lines) { [quoted] }

            it('ignores a quoted key') { expect(got).to be_nil }
          end

          context 'with three modes in one chunk' do
            let(:lines) { [bypass, plain, bypass] }

            it('gives the last of three') do
              expect(got).to eq('bypassPermissions')
            end
          end

          context 'with a cut last line' do
            let(:lines) { [bypass, cut] }

            it('gives bypass before a cut') do
              expect(got).to eq('bypassPermissions')
            end
          end

          context 'with a bypass far from the end' do
            let(:lines) { [bypass, filler] }

            it('reads a mode far back') do
              expect(got).to eq('bypassPermissions')
            end
          end

          context 'with a line longer than a chunk after it' do
            let(:lines) { [plain, bypass, filler] }

            it('reads it past a long line') do
              expect(got).to eq('bypassPermissions')
            end
          end

          context 'with a mode line over the border of two chunks' do
            let(:lines) { [plain, pad, bypass] }

            it('reads a mode on a border') do
              expect(got).to eq('bypassPermissions')
            end
          end

          context 'with a mode that is not on the top level' do
            let(:lines) { [nested] }

            it('ignores a nested mode') { expect(got).to be_nil }
          end

          context 'with a top-level string that holds the key' do
            let(:lines) { [bare] }

            it('ignores a top-level string') { expect(got).to be_nil }
          end

          context 'with a mode inside a tool result' do
            let(:lines) { [tool_line] }

            it('ignores a tool result mode') { expect(got).to be_nil }
          end

          context 'with an empty file' do
            let(:lines) { [] }

            it('gives nil for an empty file') { expect(got).to be_nil }
          end

          context 'with no line that has the key' do
            let(:lines) { [user] }

            it('gives nil with no key') { expect(got).to be_nil }
          end

          context 'with many chunks of 4 bytes and no mode' do
            around { |example| with_chunk(4) { example.run } }

            let(:lines) { [big] }

            it('gives nil over many chunks') { expect(got).to be_nil }
          end

          context 'with chunks of 4 bytes and a multi-byte sign on a border' do
            around { |example| with_chunk(4) { example.run } }

            let(:lines) { [bypass, '€€€€€€'] }

            it('reads a mode after a sign') do
              expect(got).to eq('bypassPermissions')
            end
          end
        end

        context 'when the file cannot be read' do
          before { stub(Files).open(path, 'rb') { raise files.gone } }

          it('gives nil') { expect(got).to be_nil }
        end
      end
    end
  end
end
