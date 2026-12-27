require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/helpers/acts/move_command'

describe Dude::Helpers::Acts::MoveCommand do
  include RR::DSL

  let(:sut) { described_class.new(%w[@ reed mv pine dom plum], nil, crew) }
  let(:crew) { Object.new }

  before do
    stub(crew).dudes { ['reed'] }
    stub(crew).free!(['reed'], 'pine') { raise Dude::Refusal, 'pine is in' }
    stub(crew).check(['reed'], 'plum') { raise Dude::Refusal, 'reed is off' }
  end

  describe 'a taken name for a dude that is off' do
    before { stub(crew).open!('plum') }

    it 'tells of the name' do
      expect { sut.call }.to raise_error(Dude::Refusal, 'failed: pine is in')
    end
  end

  describe 'a taken name in an unknown dom' do
    before { stub(crew).open!('plum') { raise Dude::Refusal, 'no plum' } }

    it 'tells of the dom' do
      expect { sut.call }.to raise_error(Dude::Refusal, 'failed: no plum')
    end
  end
end
