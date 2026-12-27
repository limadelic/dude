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
