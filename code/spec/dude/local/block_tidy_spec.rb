require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/block'

describe Dude::Local::Block do
  include RR::DSL

  let(:path) { '/dew/CLAUDE.local.md' }
  let(:resolver) { Object.new }
  let(:text) { Object.new }
  let(:tidy) { Object.new }
  let(:block) do
    described_class.new({}, '/fig', resolver: resolver, text: text, tidy: tidy)
  end

  before do
    stub(resolver).root { '/dew' }
    stub(resolver).fork { nil }
    stub(resolver).path { path }
    stub(text).exist?(path) { true }
  end

  context 'when there is an order to tidy' do
    before { mock(tidy).line(path) { 'Tidy it.' } }

    it 'puts it after the path' do
      expect(block.header).to eq("Your local: #{path}. Tidy it.")
    end
  end

  context 'when there is nothing to tidy' do
    before { mock(tidy).line(path) { nil } }

    it 'gives only the path' do
      expect(block.header).to eq("Your local: #{path}.")
    end
  end
end
