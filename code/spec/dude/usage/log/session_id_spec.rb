require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/usage/log/session_id'

module Dude
  module Usage
    module Log
      describe SessionId do
        let(:sut) { described_class.new }
        let(:result) { sut.call(path) }

        describe '#call' do
          context 'with direct transcript path' do
            let(:path) { '/home/.claude/projects/abc/abc123.jsonl' }

            it('direct id') { expect(result).to eq('abc123') }
          end

          context 'with subagent transcript' do
            let(:path) do
              '/home/.claude/projects/abc/abc123/subagents/agent-xyz.jsonl'
            end

            it('parent id') { expect(result).to eq('abc123') }
          end

          context 'with different session ids' do
            let(:path) { '/var/log/transcripts/sess-abc-def-123.jsonl' }

            it('special characters') do
              expect(result).to eq('sess-abc-def-123')
            end
          end

          context 'with deeply nested subagent path' do
            let(:path) do
              '/data/sessions/parent-sid-999/subagents/agent-abc.jsonl'
            end

            it('nested parent id') { expect(result).to eq('parent-sid-999') }
          end

          context 'with path without jsonl extension' do
            let(:path) { '/home/.claude/projects/abc/xyz456' }

            it('basename id') { expect(result).to eq('xyz456') }
          end

          context 'with subagent path without jsonl extension' do
            let(:path) { '/home/.claude/projects/abc/xyz456/subagents/agent-1' }

            it('parent id without extension') { expect(result).to eq('xyz456') }
          end

          context 'with numeric session id' do
            let(:path) { '/transcripts/123456789.jsonl' }

            it('numeric id') { expect(result).to eq('123456789') }
          end

          context 'with root level subagent' do
            let(:path) { '/session-abc/subagents/agent-test.jsonl' }

            it('parent from root level') { expect(result).to eq('session-abc') }
          end

          context 'with two subagents parts' do
            let(:path) { '/home/subagents/abc/abc123/subagents/agent-1.jsonl' }

            it('nearest parent id') { expect(result).to eq('abc123') }
          end

          context 'with subagents in a folder name' do
            let(:path) { '/home/subagents-notes/abc123.jsonl' }

            it('own id') { expect(result).to eq('abc123') }
          end
        end
      end
    end
  end
end
