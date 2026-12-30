require_relative '../spec_helper'
require_relative '../../lib/dude/minion'
require_relative '../../lib/dude/usage/disk/launcher'

module Dude
  describe Minion do
    let(:input) { Object.new }
    let(:rule) { Object.new }
    let(:sut) { described_class.new('dune.sage', input, rule) }
    let(:json) do
      '{"hookSpecificOutput":{"hookEventName":"PreToolUse",' \
      '"permissionDecision":"deny","permissionDecisionReason":"why"}}'
    end

    def quiet(&)
      stub(input).read(&)
      dont_allow(Terminal).puts
      dont_allow(Terminal).warn
    end

    context 'when the input is broken JSON' do
      before { quiet { '{' } }

      it('is quiet on stdout') { sut.run }
      it('is quiet on stderr') { sut.run }
    end

    context 'when the input is empty' do
      before { quiet { '' } }

      it('is quiet on stdout') { sut.run }
      it('is quiet on stderr') { sut.run }
    end

    context 'when the input cannot be read' do
      before { quiet { raise IOError } }

      it('is quiet on stdout') { sut.run }
      it('is quiet on stderr') { sut.run }
    end

    context 'when the rule fails on a JSON array' do
      before do
        stub(rule).reason([]) { raise TypeError }
        quiet { '[]' }
      end

      it('is quiet on stdout') { sut.run }
      it('is quiet on stderr') { sut.run }
    end

    context 'with a call and no reason' do
      before do
        stub(input).read { '{"session_id":"sid"}' }
        mock(rule).reason({ 'session_id' => 'sid' }) { nil }
        stub(rule).hard_kill({ 'session_id' => 'sid' }) { nil }
        dont_allow(Terminal).puts
      end

      it('prints nothing') { sut.run }
    end

    context 'with a call and no reason but a kill' do
      let(:updated) do
        '{"hookSpecificOutput":{"hookEventName":"PreToolUse",' \
          '"updatedInput":{"command":"x"}}}'
      end

      before do
        stub(input).read { '{"session_id":"sid"}' }
        stub(rule).reason({ 'session_id' => 'sid' }) { nil }
        stub(rule).hard_kill({ 'session_id' => 'sid' }) { { 'command' => 'x' } }
        mock(Terminal).puts(updated)
      end

      it('prints the updated input') { sut.run }
    end

    context 'with a call and a reason' do
      before do
        stub(input).read { '{"session_id":"sid"}' }
        mock(rule).reason({ 'session_id' => 'sid' }) { 'why' }
        mock(Terminal).puts(json)
      end

      it('denies') { sut.run }
    end

    context 'with a PermissionRequest of a minion' do
      let(:ask) do
        '{"hookSpecificOutput":{"hookEventName":"PermissionRequest",' \
          '"decision":{"behavior":"deny","message":"why"}}}'
      end
      let(:call) do
        '{"hook_event_name":"PermissionRequest","session_id":"sid"}'
      end

      before do
        stub(input).read { call }
        mock(rule).reason(
          { 'hook_event_name' => 'PermissionRequest', 'session_id' => 'sid' }
        ) { 'why' }
        mock(Terminal).puts(ask)
      end

      it('denies the prompt') { sut.run }
    end

    context 'with a reason that must be flushed' do
      before do
        stub(input).read { '{"session_id":"sid"}' }
        stub(rule).reason({ 'session_id' => 'sid' }) { 'why' }
        stub(Terminal).puts
        mock(Terminal).flush
      end

      it('flushes the answer') { sut.run }
    end

    context 'with a reason that must be printed' do
      before do
        stub(input).read { '{"session_id":"sid"}' }
        stub(rule).reason({ 'session_id' => 'sid' }) { 'why' }
        stub(Terminal).flush
        mock(Terminal).puts(json)
      end

      it('prints the answer') { sut.run }
    end

    context 'with the default input' do
      let(:desk) { Object.new }
      let(:minion) { described_class.new('dune.sage') }

      before do
        mock(Minion::Desk).new('dune.sage') { desk }
        mock(Minion::Rule).new(desk) { rule }
        stub($stdin).tty? { false }
        stub($stdin).wait_readable(1) { true }
        stub($stdin).read { '{"session_id":"sid"}' }
        mock(rule).reason({ 'session_id' => 'sid' }) { 'why' }
        mock(Terminal).puts(json)
      end

      it('denies from stdin') { minion.run }
    end

    context 'with the default rule' do
      let(:desk) { Object.new }
      let(:minion) { described_class.new('dune.sage', input) }

      before do
        mock(Minion::Desk).new('dune.sage') { desk }
        mock(Minion::Rule).new(desk) { rule }
        stub(input).read { '{}' }
        stub(rule).reason({}) { 'why' }
        mock(Terminal).puts(json)
      end

      it('denies the reason') { minion.run }
    end

    context 'with no disk of its own' do
      before { dont_allow(Usage::Disk::Launcher).new }

      it('starts no disk') { described_class.new('dune.sage', input, rule).run }
    end
  end
end
