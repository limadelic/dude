require_relative '../spec_helper'
require_relative '../../lib/dude/status_line/rate_file'

describe Dude::StatusLine::RateFile do
  include RR::DSL

  let(:path) { '/rates/price_rates.json' }
  let(:data) { { 'opus' => { 'input' => 5 } } }
  let(:read) { described_class.new(path).read }

  describe '#read' do
    before { stub(File).read(path) { '{"opus": {"input": 5}}' } }

    it('gives the rates of the file') { expect(read).to eq(data) }
  end

  describe 'the default path' do
    let(:default_path) do
      File.expand_path('../../lib/dude/status_line/price_rates.json', __dir__)
    end
    let(:default_read) { described_class.new.read }

    before { mock(File).read(default_path) { '{"opus": {"input": 5}}' } }

    it('reads the rates beside the lib') { expect(default_read).to eq(data) }
  end
end
