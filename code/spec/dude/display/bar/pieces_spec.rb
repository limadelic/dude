require_relative '../../../spec_helper'
require 'dude/display/bar'

describe Dude::Display::Bar::Pieces do
  include RR::DSL

  let(:state) { Object.new }
  let(:switch) { Object.new }
  let(:valid) { true }
  let(:sut) { described_class.new(state, switch) }
  let(:unknown) { raise_error(SystemExit, 'no piece named nope') }
  let(:broken) { raise_error(SystemExit, 'bar.json is not valid JSON') }

  before do
    stub(state).names { %w[context models] }
    stub(state).valid? { valid }
    stub(switch).word { 'on' }
  end

  describe '#set' do
    context 'with off' do
      let(:said) { output("brain is off\n").to_stdout }

      before { mock(state).set('context', false) }

      it 'puts the piece off and says so by its own word' do
        expect { sut.set('context', 'off') }.to said
      end
    end

    context 'with on' do
      before { mock(state).set('models', true) }

      it 'puts the piece on and says so' do
        expect { sut.set('models', 'on') }.to output("models is on\n").to_stdout
      end
    end
  end

  describe '#sort' do
    let(:list) { "bar on\nmodels on\nbrain off\n" }

    before do
      mock(state).sort(%w[models]) do
        stub(state).states { { 'models' => true, 'context' => false } }
      end
    end

    it 'sorts, then lists the bar and each piece in order' do
      expect { sut.sort(%w[models]) }.to output(list).to_stdout
    end
  end

  context 'with nothing to change' do
    before do
      dont_allow(state).set
      dont_allow(state).sort
    end

    it('sets no unknown piece') { expect { sut.set('nope', 'on') }.to unknown }
    it('sorts no unknown piece') { expect { sut.sort(%w[nope]) }.to unknown }

    context 'when the state is broken' do
      let(:valid) { false }

      it('sets no piece') { expect { sut.set('models', 'on') }.to broken }
      it('sorts no piece') { expect { sut.sort([]) }.to broken }
      it('names the piece first') { expect { sut.sort(%w[nope]) }.to unknown }
    end
  end
end
