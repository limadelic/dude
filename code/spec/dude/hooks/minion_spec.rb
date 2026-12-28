require_relative '../../spec_helper'
require_relative '../../../lib/dude/minion'

module Dude
  class Minion
    describe Minion do
      let(:input) { Object.new }
      let(:rule) { Object.new }
      let(:launcher) { Object.new }
      let(:sut) { described_class.new('dune.sage', input, rule, launcher) }
      let(:json) do
        '{"hookSpecificOutput":{"hookEventName":"PreToolUse",' \
        '"permissionDecision":"deny","permissionDecisionReason":"why"}}'
      end

      def quiet(&)
        stub(input).read(&)
        stub(launcher).start
        dont_allow(terminal).puts
        dont_allow(terminal).warn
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

      context 'with broken JSON' do
        before do
          stub(input).read { '{' }
          mock(launcher).start
        end

        it('starts the measurement') { sut.run }
      end

      context 'with a call and no reason' do
        before do
          stub(input).read { '{"session_id":"sid"}' }
          mock(rule).reason({ 'session_id' => 'sid' }) { nil }
          mock(launcher).start
          dont_allow(terminal).puts
        end

        it('prints nothing') { sut.run }
      end

      context 'with a call and a reason' do
        before do
          stub(input).read { '{"session_id":"sid"}' }
          mock(rule).reason({ 'session_id' => 'sid' }) { 'why' }
          mock(launcher).start
          mock(terminal).puts(json)
        end

        it('denies') { sut.run }
      end

      context 'with a reason that must be flushed before the start' do
        before do
          stub(input).read { '{"session_id":"sid"}' }
          stub(rule).reason({ 'session_id' => 'sid' }) { 'why' }
          stub(terminal).puts
          mock(terminal).flush.ordered
          mock(launcher).start.ordered
        end

        it('flushes the answer before the start') { sut.run }
      end

      context 'with a reason that must be printed before the start' do
        before do
          stub(input).read { '{"session_id":"sid"}' }
          stub(rule).reason({ 'session_id' => 'sid' }) { 'why' }
          stub(terminal).flush
          mock(terminal).puts(json).ordered
          mock(launcher).start.ordered
        end

        it('prints the answer before the start') { sut.run }
      end

      context 'when the launcher fails after a reason' do
        before do
          stub(input).read { '{"session_id":"sid"}' }
          stub(rule).reason({ 'session_id' => 'sid' }) { 'why' }
          stub(launcher).start { raise IOError }
          mock(terminal).puts(json)
        end

        it('still denies') { sut.run }
      end

      context 'with the default input' do
        let(:desk) { Object.new }
        let(:minion) { described_class.new('dune.sage') }

        before do
          mock(Desk).new('dune.sage') { desk }
          mock(Rule).new(desk) { rule }
          stub(Disk).launcher { launcher }
          stub(launcher).start
          stub($stdin).tty? { false }
          stub($stdin).wait_readable(1) { true }
          stub($stdin).read { '{"session_id":"sid"}' }
          mock(rule).reason({ 'session_id' => 'sid' }) { 'why' }
          mock(terminal).puts(json)
        end

        it('denies from stdin') { minion.run }
      end

      context 'with the default rule' do
        let(:desk) { Object.new }
        let(:minion) { described_class.new('dune.sage', input) }

        before do
          mock(Desk).new('dune.sage') { desk }
          mock(Rule).new(desk) { rule }
          stub(Disk).launcher { launcher }
          stub(launcher).start
          stub(input).read { '{}' }
          stub(rule).reason({}) { 'why' }
          mock(terminal).puts(json)
        end

        it('denies the reason') { minion.run }
      end
    end
  end
end
