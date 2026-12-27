require_relative '../../../spec_helper'
require 'dude/display/bar'

describe Dude::Display::Bar::Pieces do
  include RR::DSL

  let(:state) { Object.new }
  let(:switch) { Object.new }
  let(:valid) { true }
  let(:word) { 'on' }
  let(:sut) { described_class.new(state, switch) }
  let(:unknown) { raise_error(SystemExit, 'no piece named nope') }
  let(:broken) { raise_error(SystemExit, 'bar.json is not valid JSON') }

  def tell(...)
    sut.public_send(...)
  rescue SystemExit => e
    raise "stopped: #{e.message}"
  end

  before do
    stub(state).names { %w[context models] }
    stub(state).valid? { valid }
    stub(switch).word { word }
    dont_allow(switch).on
    dont_allow(switch).off
    dont_allow(Dude::Settings::SettingsFile).new
  end

  describe '#set' do
    context 'with off' do
      let(:said) { output("brain is off\n").to_stdout }

      before { mock(state).set('context', false) }

      it 'puts the piece off and says so by its own word' do
        expect { tell(:set, 'context', 'off') }.to said
      end
    end

    context 'with on' do
      let(:said) { output("models is on\n").to_stdout }

      before { mock(state).set('models', true) }

      it 'puts the piece on and says so' do
        expect { tell(:set, 'models', 'on') }.to said
      end
    end
  end

  describe '#sort' do
    let(:list) { "bar #{word}\nmodels on\nbrain off\n" }

    before do
      mock(state).sort(%w[models context]) do
        stub(state).states { { 'models' => true, 'context' => false } }
      end
    end

    it 'sorts, then lists the bar and each piece in order' do
      expect { tell(:sort, %w[models context]) }.to output(list).to_stdout
    end

    context 'with the bar off' do
      let(:word) { 'off' }

      it 'lists the bar as off' do
        expect { tell(:sort, %w[models context]) }.to output(list).to_stdout
      end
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
