require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/roster/lock'

describe Dude::Dudes::Roster::Lock do
  include RR::DSL

  let(:sut) { described_class.new('/fig/roster.json') }
  let(:folder) { Object.new }

  before do
    stub(FileUtils).mkdir_p('/fig')
    stub(File).open('/fig') { folder }
    stub(folder).flock(File::LOCK_EX)
    stub(folder).close
  end

  def rescued(&work)
    work.call
  rescue RuntimeError
    nil
  end

  it('gives back the value of the work') { expect(sut.hold { 7 }).to eq(7) }

  context 'when the folder is made' do
    before { mock(FileUtils).mkdir_p('/fig') }

    it('makes the folder of the roster') { sut.hold {} }
  end

  context 'when the folder is opened' do
    before { mock(File).open('/fig') { folder } }

    it('opens the folder, not the file') { sut.hold {} }
  end

  context 'when the folder is locked' do
    before { mock(folder).flock(File::LOCK_EX) }

    it('locks the folder exclusively') { sut.hold {} }
  end

  context 'when the work ends' do
    before { mock(folder).close }

    it('closes the folder') { sut.hold {} }
  end

  context 'when the work raises' do
    before { mock(folder).close }

    it('closes it anyway') { rescued { sut.hold { raise 'boom' } } }
  end
end
