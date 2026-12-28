require_relative '../spec_helper'
require 'dude/bar'

describe Dude::Bar do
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
  let(:unknown) { raise_error(SystemExit, 'failed: no piece named nope') }
  let(:refused) do
    raise_error(SystemExit, usage).and output("#{usage}\n").to_stderr
  end
  let(:usage) do
    "Usage: dude bar [on|off|PIECE|PIECE on|off|sort [PIECE...]]\n" \
      'pieces: brain pomo usage models account'
  end

  def answer(*words)
    sut.run(words)
  rescue SystemExit => e
    e.message
  end

  before { stub(state).names { %w[context models] } }

  it 'prints the usage for three words' do
    expect { sut.run(%w[models on off]) }.to refused
  end

  it 'prints the usage for three words with a bad one' do
    expect { sut.run(%w[nope on off]) }.to refused
  end

  it 'names a bad word after a switch' do
    expect { sut.run(%w[on nope]) }.to unknown
  end

  it('names a bad word') { expect { sut.run(%w[nope]) }.to unknown }

  it 'names a bad word after a piece' do
    expect { sut.run(%w[brain nope]) }.to unknown
  end

  context 'with a name' do
    before { mock(show).named('lark') { :named } }

    it('shows the bar of the name') { expect(sut.named('lark')).to eq :named }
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

    it('shows the bar') { expect(answer).to eq :bar }
    it('shows a piece') { expect(answer('brain')).to eq :brain }
    it('goes on') { expect(answer('on')).to eq :on }
    it('goes off') { expect(answer('off')).to eq :off }
    it('sets a piece') { expect(answer('brain', 'off')).to eq :set }

    it 'sorts by the words of the pieces' do
      expect(answer('sort', 'models', 'brain')).to eq :sorted
    end

    it('sorts no names') { expect(answer('sort')).to eq :listed }
  end
end
