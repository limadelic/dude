require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/lists/list'

describe Dude::Dudes::Lists::List do
  include RR::DSL

  let(:real) { Object.new }
  let(:agents) { Object.new }
  let(:store) { Object.new }
  let(:jobs) { Object.new }

  before do
    mock(Dude::Transcript::DudeRegistry).new { real }
    mock(real).load
  end

  it('loads a DudeRegistry') { described_class.new(agents, store) }

  context 'when the agents are left out' do
    before do
      mock(Dude::Loops::Agents).new { agents }
      mock(Dude::Dom::Store).new { store }
      mock(Dude::Job::Reader).new { jobs }
    end

    it('loads the Agents') { described_class.new }
  end

  context 'when the store is left out' do
    before do
      mock(Dude::Dom::Store).new { store }
      mock(Dude::Job::Reader).new { jobs }
    end

    it('loads the Store') { described_class.new(agents) }
  end

  context 'when the jobs are left out' do
    before { mock(Dude::Job::Reader).new { jobs } }

    it('loads the Reader') { described_class.new(agents, store) }
  end
end
