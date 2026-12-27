require_relative '../../spec_helper'
require_relative '../../../lib/dude/minion'

describe Dude::Minion do
  include RR::DSL

  let(:input) { Object.new }
  let(:rule) { Object.new }
  let(:sut) { described_class.new('dune.sage', input, rule) }

  def quiet(&)
    stub(input).read(&)
    expect { sut.run }.not_to raise_error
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

    it('is quiet') { quiet { '[]' } }
  end

  context 'with a call' do
    let(:why) { nil }

    before do
      stub(input).read { '{"session_id":"sid"}' }
      mock(rule).reason({ 'session_id' => 'sid' }) { why }
    end

    it('is quiet') { expect { sut.run }.not_to output.to_stdout }

    context 'with a reason' do
      let(:why) { 'why' }
      let(:deny) do
        '{"hookSpecificOutput":{"hookEventName":"PreToolUse",' \
          '"permissionDecision":"deny","permissionDecisionReason":"why"}}'
      end

      it('denies') { expect { sut.run }.to output("#{deny}\n").to_stdout }
    end
  end
end

describe Dude::Minion, 'with an input that sends nothing' do
  include RR::DSL

  let(:input) { Object.new }
  let(:rule) { Object.new }
  let(:minion) { described_class.new('dune.sage', input, rule) }

  before do
    mock(input).read { '' }
    stub(rule).reason { 'why' }
  end

  it('is quiet') { expect { minion.run }.not_to output.to_stdout }
end

describe Dude::Minion, 'with the default input' do
  include RR::DSL

  let(:desk) { Object.new }
  let(:rule) { Object.new }
  let(:minion) { described_class.new('dune.sage') }

  before do
    mock(Dude::Minion::Desk).new('dune.sage') { desk }
    mock(Dude::Minion::Rule).new(desk) { rule }
    stub($stdin).tty? { false }
    stub($stdin).wait_readable(1) { true }
    stub($stdin).read { '{"session_id":"sid"}' }
    mock(rule).reason({ 'session_id' => 'sid' }) { 'why' }
  end

  it('denies from stdin') { expect { minion.run }.to output(/why/).to_stdout }
end

describe Dude::Minion, 'with the default rule' do
  include RR::DSL

  let(:input) { Object.new }
  let(:desk) { Object.new }
  let(:rule) { Object.new }
  let(:minion) { described_class.new('dune.sage', input) }

  before do
    mock(Dude::Minion::Desk).new('dune.sage') { desk }
    mock(Dude::Minion::Rule).new(desk) { rule }
    stub(input).read { '{}' }
    stub(rule).reason { 'why' }
  end

  it('builds its rule') { expect { minion.run }.to output(/why/).to_stdout }
end
