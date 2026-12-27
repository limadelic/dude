require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/roster/lock'

describe Dude::Dudes::Roster::Lock do
  include RR::DSL

  let(:sut) { described_class.new('/fig/roster.json') }
  let(:folder) { Object.new }
  let(:work) { Object.new }

  def rescued(&work)
    work.call
  rescue RuntimeError
    nil
  end

  before do
    mock(FileUtils).mkdir_p('/fig').ordered
    mock(File).open('/fig') { folder }.ordered
    mock(folder).flock(File::LOCK_EX).ordered
    mock(work).call { 7 }.ordered
    mock(folder).close.ordered
  end

  it('gives back the value') { expect(sut.hold { work.call }).to eq(7) }
  it('runs the work inside the lock') { sut.hold { work.call } }
  it('closes it anyway') { rescued { sut.hold { work.call && raise('boom') } } }
end
