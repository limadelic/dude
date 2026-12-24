require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/restore_command'
require_relative 'usage_examples'

describe Dude::Helpers::RestoreCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[silo otter -rm] }
  let(:registry) { Object.new }
  let(:retire) { Object.new }

  before do
    stub(Dude::Helpers::RetireCommand).new(words, registry) { retire }
  end

  describe '#call' do
    it 'brings the silos back' do
      mock(retire).restore
      sut.call
    end

    context 'when -rm has no filter' do
      let(:words) { %w[-rm] }

      it 'needs a name' do
        expect do
          expect { sut.call }.to raise_error(SystemExit)
        end.to output("failed: -rm needs a name\n").to_stderr
      end
    end
  end
end

describe Dude::Helpers::RestoreCommand, 'when the set is everybody' do
  it 'refuses it before it brings anything back' do
    expect { described_class.new(%w[-rm ls], Object.new).call }
      .to raise_error(SystemExit)
  end
end
