require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/power/on_command'
require_relative '../../examples/usage_examples'

describe Dude::Helpers::Power::OnCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[dom fig on] }
  let(:registry) { Object.new }
  let(:switch) { Object.new }

  before do
    stub(Dude::Helpers::Power::SwitchCommand).new(words, registry) { switch }
  end

  describe '#call' do
    it 'turns the set on' do
      mock(switch).on
      sut.call
    end

    context 'when on is given to a color' do
      let(:words) { %w[dom fig color on] }

      it 'turns the set on' do
        mock(switch).on
        sut.call
      end
    end
  end
end
