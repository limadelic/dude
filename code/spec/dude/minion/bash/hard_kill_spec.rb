require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/minion'

module Dude
  describe Minion::Bash::HardKill do
    let(:tool_input) { { 'command' => 'ls' } }
    let(:data) do
      {
        'hook_event_name' => 'PreToolUse',
        'permission_mode' => 'bypassPermissions',
        'tool_name' => 'Bash',
        'tool_input' => tool_input
      }
    end
    let(:left) { 60 }
    let(:watcher) { Minion::Bash::Watcher }
    let(:input) { described_class.new(data, left).input }

    before { stub(watcher).wrap('ls', 59) { 'w59' } }

    it('wraps the command with the time left less 1 second') do
      expect(input['command']).to eq 'w59'
    end

    context 'with a description' do
      let(:tool_input) { { 'command' => 'ls', 'description' => 'd' } }

      it('keeps the description') { expect(input['description']).to eq 'd' }
    end

    context 'with a timeout smaller than the time left' do
      let(:tool_input) { { 'command' => 'ls', 'timeout' => 30_000 } }

      before { stub(watcher).wrap('ls', 29) { 'w29' } }

      it('wraps with the timeout less 1 second') do
        expect(input['command']).to eq 'w29'
      end
    end

    context 'with no time left' do
      let(:left) { nil }

      before { stub(watcher).wrap('ls', 119) { 'w119' } }

      it('wraps with the default timeout less 1 second') do
        expect(input['command']).to eq 'w119'
      end

      it('keeps the timeout') { expect(input.key?('timeout')).to be false }
    end

    context 'with a git commit' do
      let(:tool_input) { { 'command' => 'git commit' } }
      let(:left) { 300 }

      before { stub(watcher).wrap('git commit', 299) { 'w299' } }

      it('takes the time left as the timeout') do
        expect(input['timeout']).to eq 300_000
      end

      it('wraps with the time left less 1 second') do
        expect(input['command']).to eq 'w299'
      end
    end

    context 'with a git commit with options before the words' do
      let(:tool_input) { { 'command' => 'git -C /tmp/fern commit -m x' } }
      let(:left) { 300 }

      before do
        stub(watcher).wrap('git -C /tmp/fern commit -m x', 299) { 'w299' }
      end

      it('takes the time left as the timeout') do
        expect(input['timeout']).to eq 300_000
      end
    end

    context 'with a git log and an echo of commit' do
      let(:tool_input) { { 'command' => 'git log; echo commit' } }

      before { stub(watcher).wrap('git log; echo commit', 59) { 'w' } }

      it('keeps the timeout') { expect(input.key?('timeout')).to be false }
    end

    context 'with a git push and more time left than Bash allows' do
      let(:tool_input) { { 'command' => 'git push' } }
      let(:left) { 900 }

      before { stub(watcher).wrap('git push', 599) { 'w599' } }

      it('takes the maximum of Bash as the timeout') do
        expect(input['timeout']).to eq 600_000
      end

      it('wraps with the maximum less 1 second') do
        expect(input['command']).to eq 'w599'
      end
    end

    context 'with an install' do
      let(:tool_input) { { 'command' => 'make install' } }
      let(:left) { 300 }

      before { stub(watcher).wrap('make install', 299) { 'w' } }

      it('takes the time left as the timeout') do
        expect(input['timeout']).to eq 300_000
      end
    end

    context 'with a git status' do
      let(:tool_input) { { 'command' => 'git status' } }

      before { stub(watcher).wrap('git status', 59) { 'w' } }

      it('keeps the timeout') { expect(input.key?('timeout')).to be false }
    end

    context 'with a timeout as a string' do
      let(:tool_input) { { 'command' => 'ls', 'timeout' => '30000' } }

      before { stub(watcher).wrap('ls', 29) { 'w29' } }

      it('wraps with the timeout less 1 second') do
        expect(input['command']).to eq 'w29'
      end
    end

    context 'with a timeout over the maximum' do
      let(:tool_input) { { 'command' => 'ls', 'timeout' => 900_000 } }
      let(:left) { 900 }

      before { stub(watcher).wrap('ls', 599) { 'w599' } }

      it('wraps with the maximum less 1 second') do
        expect(input['command']).to eq 'w599'
      end
    end

    context 'with a gem install' do
      let(:tool_input) { { 'command' => 'gem install duder' } }
      let(:left) { 300 }

      before { stub(watcher).wrap('gem install duder', 299) { 'w' } }

      it('takes the time left as the timeout') do
        expect(input['timeout']).to eq 300_000
      end
    end

    context 'with a cat of install.md' do
      let(:tool_input) { { 'command' => 'cat install.md' } }

      before { stub(watcher).wrap('cat install.md', 59) { 'w' } }

      it('keeps the timeout') { expect(input.key?('timeout')).to be false }
    end

    context 'with a command already wrapped' do
      let(:trap) { Minion::Bash::Watcher::TRAP }
      let(:old) { "#{trap}\n(dude minion timer 59 $$ >/dev/null 2>&1 &)\nls" }
      let(:tool_input) { { 'command' => old } }

      it('is nil') { expect(input).to be_nil }
    end

    context 'with the words of the timer in a grep' do
      let(:tool_input) { { 'command' => "grep 'minion timer ' log" } }

      before { stub(watcher).wrap(tool_input['command'], 59) { 'w' } }

      it('gets its time limit') { expect(input['command']).to eq 'w' }
    end

    context 'with a trap of its own' do
      let(:tool_input) { { 'command' => "trap 'echo bye' EXIT\nls" } }

      before { stub(watcher).wrap(tool_input['command'], 59) { 'w' } }

      it('gets the limit') { expect(input['command']).to eq 'w' }
    end

    context 'with a PermissionRequest' do
      let(:data) { super().merge('hook_event_name' => 'PermissionRequest') }

      it('is nil') { expect(input).to be_nil }
    end

    context 'with the default permission mode' do
      let(:data) { super().merge('permission_mode' => 'default') }

      it('is nil') { expect(input).to be_nil }
    end

    context 'with an Edit' do
      let(:data) { super().merge('tool_name' => 'Edit') }

      it('is nil') { expect(input).to be_nil }
    end
  end
end
