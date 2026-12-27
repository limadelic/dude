require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/helpers/acts/kit'

describe Dude::Helpers::Acts::Kit do
  include RR::DSL

  let(:sut) { described_class.new([]) }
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
end
