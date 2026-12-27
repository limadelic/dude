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

  context 'with a JSON array' do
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

      it('denies') { expect { sut.run }.to output(/"deny".*:"why"/).to_stdout }
    end
  end
end

describe Dude::Minion, 'with an input that never sends' do
  include RR::DSL

  let(:io) { Object.new }
  let(:rule) { Object.new }
  let(:input) { Dude::Display::Bar::Input.new(io) }
  let(:minion) { described_class.new('dune.sage', input, rule) }

  before do
    stub(io).tty? { false }
    mock(io).wait_readable(1) { nil }
    dont_allow(io).read
    stub(rule).reason { 'why' }
  end

  it('is quiet') { expect { minion.run }.not_to output.to_stdout }
end

describe Dude::Minion, 'with the default input' do
  include RR::DSL

  let(:input) { Object.new }
  let(:rule) { Object.new }
  let(:minion) { described_class.new('dune.sage') }

  before do
    mock(Dude::Display::Bar::Input).new { input }
    stub(Dude::Minion::Rule).new { rule }
    stub(input).read { '{}' }
    stub(rule).reason { nil }
  end

  it('reads the bar input') { expect { minion.run }.not_to output.to_stdout }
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
    stub(rule).reason { nil }
  end

  it('builds its rule') { expect { minion.run }.not_to output.to_stdout }
end
