require_relative '../../spec_helper'
require_relative '../../../lib/dude/job/state'

describe Dude::Job::State do
  include RR::DSL

  let(:path) { '/fixture/state.json' }
  let(:read) { described_class.read(path) }

  before { mock(JSON).load_file(path) { { 'name' => 'robin' } } }

  it('reads the json of the path') { expect(read).to eq('name' => 'robin') }
end
