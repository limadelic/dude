require_relative '../../spec_helper'
require 'dude/display/bar'

describe Dude::Display::Bar do
  include RR::DSL

  let(:state) { Object.new }
  let(:switch) { Object.new }
  let(:pieces) { Object.new }
  let(:show) { Object.new }
  let(:sut) do
    described_class.new(
      state: state, switch: switch, pieces: pieces, show: show
    )
  end
  let(:unknown) { raise_error(SystemExit, 'no piece named nope') }
  let(:usage) do
    "Usage: dude bar [on|off|PIECE|PIECE on|off|sort [PIECE...]]\n" \
      'pieces: brain pomo usage models account'
  end

  before { stub(state).names { %w[context models] } }

  it 'prints the usage for three words' do
    expect { sut.run(%w[models on off]) }.to raise_error(SystemExit, usage)
  end

  it 'prints the usage for three words with a bad one' do
    expect { sut.run(%w[nope on off]) }.to raise_error(SystemExit, usage)
  end

  it 'names a bad word after a switch' do
    expect { sut.run(%w[on nope]) }.to unknown
  end

  it('names a bad word') { expect { sut.run(%w[nope]) }.to unknown }

  it 'names a bad word after a piece' do
    expect { sut.run(%w[brain nope]) }.to unknown
  end

  context 'with a word for each part' do
    before do
      stub(show).run([]) { :bar }
      stub(show).run(%w[context]) { :brain }
      stub(switch).on { :on }
      stub(switch).off { :off }
      stub(pieces).set('context', 'off') { :set }
      stub(pieces).sort(%w[models context]) { :sorted }
      stub(pieces).sort([]) { :listed }
    end

    it('shows the bar') { expect(sut.run([])).to eq :bar }
    it('shows a piece') { expect(sut.run(%w[brain])).to eq :brain }
    it('goes on') { expect(sut.run(%w[on])).to eq :on }
    it('goes off') { expect(sut.run(%w[off])).to eq :off }
    it('sets a piece') { expect(sut.run(%w[brain off])).to eq :set }
    it('sorts') { expect(sut.run(%w[sort models brain])).to eq :sorted }
    it('sorts no names') { expect(sut.run(%w[sort])).to eq :listed }
  end
end
