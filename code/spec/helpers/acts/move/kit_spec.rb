require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/helpers/acts/kit'

describe Dude::Helpers::Acts::Kit do
  include RR::DSL

  let(:sut) { described_class.new(['wren']) }
  let(:job) { Object.new }

  shared_examples 'a job' do |act, type, *args|
    before do
      mock(type).new(*args) { job }
      mock(job).call { :done }
    end

    it("runs #{act}") { expect(sut.public_send(act, *args)).to eq(:done) }
  end

  it_behaves_like(
    'a job', :unfork, Dude::Dudes::Moves::Unfork, 'wren', 'pine', 'plum', :rows
  )
  it_behaves_like(
    'a job', :rehome, Dude::Dudes::Moves::Relocate::Move, 'pine', 'plum', :rows
  )
  it_behaves_like 'a job', :sort, Dude::Dom::Jobs::Sort, 'plum'

  describe '#store' do
    before { mock(Dude::Dom::Store).new(:rows) { :store } }

    it('is the store of the roster') { expect(sut.store(:rows)).to eq(:store) }
  end

  describe '#takeover' do
    before { mock(Dude::Dudes::Aside).takeover(:rows, ['wren']) { :done } }

    it('sets the names aside') { expect(sut.takeover(:rows)).to eq(:done) }
  end

  describe '#aside' do
    before { mock(Dude::Dudes::Aside).plan(:rows, ['wren']) { [:plan] } }

    it('plans for the words') { expect(sut.aside(:rows)).to eq([:plan]) }
  end

  describe '#rename' do
    let(:rename) { sut.rename([:wren], 'pine', :rows) }

    before do
      mock(Dude::Dudes::Moves::MvNames).rename([:wren], 'pine', :rows) { :done }
    end

    it('renames the dude') { expect(rename).to eq(:done) }
  end

  describe '#free!' do
    let(:free) { sut.free!([:wren], 'pine', :rows) }

    before do
      mock(Dude::Dudes::Moves::Rename).new([:wren], 'pine', :rows) { job }
      mock(job).check { :done }
    end

    it('checks the rename') { expect(free).to eq(:done) }
  end

  describe '#family' do
    before { mock(Dude::Helpers::Acts::Family).new('plum', :rows) { :family } }

    it('is of the dom') { expect(sut.family('plum', :rows)).to eq(:family) }
  end

  describe '#dudes' do
    before do
      mock(Dude::Helpers::Target::Targets)
        .new(['wren'], :rows, takeover: false) { job }
      mock(job).call { [:wren] }
    end

    it('sets nothing aside') { expect(sut.dudes(:rows)).to eq([:wren]) }
  end

  describe '#registry' do
    before do
      mock(Dude::Transcript::DudeRegistry).new { job }
      mock(job).load
    end

    it('is loaded') { expect(sut.registry).to be(job) }
  end
end
