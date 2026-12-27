require_relative '../../spec_helper'
require_relative '../../../lib/dude/minion'

describe Dude::Minion do
  include RR::DSL

  let(:input) { Object.new }
  let(:rule) { Object.new }
  let(:sut) { described_class.new('dune.sage', input, rule) }
  let(:out) do
    '{"hookSpecificOutput":{"hookEventName":"PreToolUse",' \
      '"permissionDecision":"deny","permissionDecisionReason":"why"}}' + "\n"
  end

  def quiet(&)
    stub(input).read(&)
    mute
  end

  def mute
    expect { sut.run }.not_to output.to_stdout
    expect { sut.run }.not_to output.to_stderr
  end

  it('is quiet with broken JSON') { quiet { '{' } }
  it('is quiet with no input') { quiet { '' } }
  it('is quiet when it cannot read') { quiet { raise IOError } }

  context 'when the rule fails on a JSON array' do
    before { stub(rule).reason([]) { raise TypeError } }

    it('is quiet when the rule raises') { quiet { '[]' } }
  end

  context 'with a call and no reason' do
    before do
      stub(input).read { '{"session_id":"sid"}' }
      mock(rule).reason({ 'session_id' => 'sid' }) { nil }
    end

    it('prints nothing') { expect { sut.run }.not_to output.to_stdout }
  end

  context 'with a call and a reason' do
    before do
      stub(input).read { '{"session_id":"sid"}' }
      mock(rule).reason({ 'session_id' => 'sid' }) { 'why' }
    end

    it('denies') { expect { sut.run }.to output(out).to_stdout }
  end

  context 'with the default input' do
    let(:desk) { Object.new }
    let(:minion) { described_class.new('dune.sage') }

    before do
      mock(Dude::Minion::Desk).new('dune.sage') { desk }
      mock(Dude::Minion::Rule).new(desk) { rule }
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
      stub(input).read { '{}' }
      stub(rule).reason({}) { 'why' }
    end

    it('denies the reason') { expect { minion.run }.to output(out).to_stdout }
  end
end
