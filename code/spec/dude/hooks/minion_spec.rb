require_relative '../../spec_helper'
require_relative '../../../lib/dude/minion'

describe Dude::Minion do
  include RR::DSL

  let(:input) { Object.new }
  let(:rule) { Object.new }
  let(:launcher) { Object.new }
  let(:sut) { described_class.new('dune.sage', input, rule, launcher) }
  let(:out) do
    '{"hookSpecificOutput":{"hookEventName":"PreToolUse",' \
      '"permissionDecision":"deny","permissionDecisionReason":"why"}}' + "\n"
  end

  def quiet(&)
    stub(input).read(&)
    stub(launcher).start
  end

  context 'when the input is broken JSON' do
    before { quiet { '{' } }

    it('is quiet on stdout') { expect { sut.run }.not_to output.to_stdout }
    it('is quiet on stderr') { expect { sut.run }.not_to output.to_stderr }
  end

  context 'when the input is empty' do
    before { quiet { '' } }

    it('is quiet on stdout') { expect { sut.run }.not_to output.to_stdout }
    it('is quiet on stderr') { expect { sut.run }.not_to output.to_stderr }
  end

  context 'when the input cannot be read' do
    before { quiet { raise IOError } }

    it('is quiet on stdout') { expect { sut.run }.not_to output.to_stdout }
    it('is quiet on stderr') { expect { sut.run }.not_to output.to_stderr }
  end

  context 'when the rule fails on a JSON array' do
    before do
      stub(rule).reason([]) { raise TypeError }
      quiet { '[]' }
    end

    it('is quiet on stdout') { expect { sut.run }.not_to output.to_stdout }
    it('is quiet on stderr') { expect { sut.run }.not_to output.to_stderr }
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
    end

    it('prints nothing') { expect { sut.run }.not_to output.to_stdout }
  end

  context 'with a call and a reason' do
    before do
      stub(input).read { '{"session_id":"sid"}' }
      mock(rule).reason({ 'session_id' => 'sid' }) { 'why' }
      mock(launcher).start
    end

    it('denies') { expect { sut.run }.to output(out).to_stdout }
  end

  context 'with a reason that must be flushed before the start' do
    before do
      stub(input).read { '{"session_id":"sid"}' }
      stub(rule).reason({ 'session_id' => 'sid' }) { 'why' }
      stub($stdout).puts
      mock($stdout).flush.ordered
      mock(launcher).start.ordered
    end

    it('flushes the answer before the start') { sut.run }
  end

  context 'with a reason that must be printed before the start' do
    before do
      stub(input).read { '{"session_id":"sid"}' }
      stub(rule).reason({ 'session_id' => 'sid' }) { 'why' }
      stub($stdout).flush
      mock($stdout).puts(out.chomp).ordered
      mock(launcher).start.ordered
    end

    it('prints the answer before the start') { sut.run }
  end

  context 'when the launcher fails after a reason' do
    before do
      stub(input).read { '{"session_id":"sid"}' }
      stub(rule).reason({ 'session_id' => 'sid' }) { 'why' }
      stub(launcher).start { raise IOError }
    end

    it('still denies') { expect { sut.run }.to output(out).to_stdout }
  end

  context 'with the default input' do
    let(:desk) { Object.new }
    let(:minion) { described_class.new('dune.sage') }

    before do
      mock(Dude::Minion::Desk).new('dune.sage') { desk }
      mock(Dude::Minion::Rule).new(desk) { rule }
      stub(Dude::Disk::Launcher).new { launcher }
      stub(launcher).start
      stub($stdin).tty? { false }
      stub($stdin).wait_readable(1) { true }
      stub($stdin).read { '{"session_id":"sid"}' }
      mock(rule).reason({ 'session_id' => 'sid' }) { 'why' }
    end

    it('denies from stdin') { expect { minion.run }.to output(out).to_stdout }
  end

  context 'with the default rule' do
    let(:desk) { Object.new }
    let(:minion) { described_class.new('dune.sage', input) }

    before do
      mock(Dude::Minion::Desk).new('dune.sage') { desk }
      mock(Dude::Minion::Rule).new(desk) { rule }
      stub(Dude::Disk::Launcher).new { launcher }
      stub(launcher).start
      stub(input).read { '{}' }
      stub(rule).reason({}) { 'why' }
    end

    it('denies the reason') { expect { minion.run }.to output(out).to_stdout }
  end
end
