require_relative '../../spec_helper'
require_relative '../../../lib/dude/job/state'

describe Dude::Job::State do
  include RR::DSL

  let(:path) { '/fixture/state.json' }
  let(:files) { Object.new }
  let(:data) { { 'name' => 'robin' } }
  let(:text) { JSON.generate(data) }
  let(:parsed) { described_class.read(path, files:) }

  before { stub(files).read(path) { text } }

  it('reads the json from the given files') { expect(parsed).to eq(data) }

  context 'by default' do
    let(:parsed) { described_class.read(path) }

    before { mock(Dude::Files).read(path) { text } }

    it('reads the json from the disk by default') { expect(parsed).to eq(data) }
  end

  context 'when the file is empty' do
    let(:text) { '' }

    it('fails on empty') { expect { parsed }.to raise_error(JSON::ParserError) }
  end
end
