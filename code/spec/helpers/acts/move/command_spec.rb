require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/helpers/acts/move_command'

describe Dude::Helpers::Acts::MoveCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, :rows) }
  let(:words) { %w[@ reed mv dom plum] }
  let(:crew) { Object.new }

  before do
    mock(Dude::Helpers::Acts::Kit).new(words) { :kit }
    mock(Dude::Helpers::Acts::Crew).new(:rows, :kit) { crew }
    mock(crew).open!('plum') { raise Dude::Refusal, 'plum is removed' }
  end

  it 'gives the words and the roster to its crew' do
    expect { sut.call }.to raise_error(Dude::Refusal, /plum is removed/)
  end
end
