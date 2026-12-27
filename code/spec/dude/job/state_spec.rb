require_relative '../../spec_helper'
require_relative '../../../lib/dude/job/state'

describe Dude::Job::State do
  include RR::DSL

  let(:path) { '/fixture/state.json' }
  let(:json) { { 'name' => 'robin' } }
  let(:read) { described_class.read(path) }

  before { mock(JSON).load_file(path) { json } }

  it('reads the json of the path') { expect(read).to eq(json) }
end
