require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/power/restore_command'
require_relative '../../examples/usage_examples'

describe Dude::Helpers::Power::RestoreCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[@ otter -rm] }
  let(:registry) { Object.new }
  let(:restore) { Object.new }

  before do
    stub(Dude::Helpers::Power::Restore).new(words, registry) { restore }
  end

  describe '#call' do
    context 'when the dudes are named' do
      before { mock(restore).call }

      it 'brings the dudes back' do
        sut.call
      end
    end
  end
end

describe Dude::Helpers::Power::RestoreCommand, 'when the set is everybody' do
  include RR::DSL

  let(:sut) { described_class.new(%w[-rm ls], Object.new) }

  before { dont_allow(Dude::Helpers::Power::Restore).new }

  it 'refuses it before it brings anything back' do
    expect { sut.call }.to raise_error(SystemExit)
  end
end
