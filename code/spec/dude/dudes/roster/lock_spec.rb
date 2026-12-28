require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/roster/lock'

describe Dude::Dudes::Roster::Lock do
  include RR::DSL

  let(:sut) { described_class.new('/fig/roster.json') }
  let(:folder) { Object.new }
  let(:work) { Object.new }

  before do
    mock(FileUtils).mkdir_p('/fig').ordered
    mock(File).open('/fig') { folder }.ordered
    mock(folder).flock(File::LOCK_EX).ordered
  end

  context 'when the work is done' do
    before do
      mock(work).call { 7 }.ordered
      mock(folder).close.ordered
    end

    it('gives back the value') { expect(sut.hold { work.call }).to eq(7) }
    it('runs the work inside the lock') { sut.hold { work.call } }
  end

  context 'when the work raises' do
    before do
      mock(work).call { raise 'boom' }.ordered
      mock(folder).close.ordered
    end

    it('closes it') { expect { sut.hold { work.call } }.to raise_error('boom') }
  end
end
