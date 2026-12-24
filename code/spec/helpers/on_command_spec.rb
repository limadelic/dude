require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/on_command'
require_relative 'usage_examples'

describe Dude::Helpers::OnCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[dom fig on] }
  let(:registry) { Object.new }
  let(:switch) { Object.new }

  before do
    stub(Dude::Helpers::SwitchCommand).new(words, registry) { switch }
  end

  describe '#call' do
    it 'turns the set on' do
      mock(switch).on
      sut.call
    end

    context 'when on is given to a color' do
      let(:words) { %w[ls color on] }

      it 'turns the set on' do
        mock(switch).on
        sut.call
      end
    end

    context 'when on has no filter' do
      let(:words) { %w[on] }

      it 'needs a name' do
        expect do
          expect { sut.call }.to raise_error(SystemExit)
        end.to output("failed: on needs a name\n").to_stderr
      end
    end
  end
end
