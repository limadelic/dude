require_relative '../../spec_helper'
require_relative '../../../lib/dude/job/state'

describe Dude::Job::State do
  include RR::DSL

  let(:path) { '/fixture/state.json' }
  let(:files) { Object.new }
  let(:data) { { 'name' => 'robin' } }
  let(:text) { JSON.generate(data) }
  let(:read) { described_class.read(path, files:) }

  before { stub(files).read(path) { text } }

  it('reads the json of the path') { expect(read).to eq(data) }

  context 'by default' do
    let(:read) { described_class.read(path) }

    before { mock(File).read(path) { text } }

    it('reads the json from the disk') { expect(read).to eq(data) }
  end

  context 'when the file is empty' do
    let(:text) { '' }

    it('raises if empty') { expect { read }.to raise_error(JSON::ParserError) }
  end
end
