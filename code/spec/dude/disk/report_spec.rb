require_relative '../../spec_helper'
require_relative '../../../lib/dude/disk/report'

describe Dude::Disk::Report do
  include RR::DSL

  let(:measured) { Object.new }
  let(:free) { Object.new }
  let(:note) { nil }
  let(:text) { described_class.new(measured, free).to_s }
  let(:table) { "dude  101 GB\ntmp     7 GB\nfree   16 GB" }

  before do
    stub(free).size { 16 }
    stub(measured).sizes { { 'dude' => 101, 'tmp' => 7 } }
    stub(measured).note { note }
  end

  it('puts the numbers in line') { expect(text).to eq(table) }

  context 'with an old measurement' do
    let(:note) { 'measured Dec 5 14:05' }

    it('ends with its time') { expect(text).to eq("#{table}\n#{note}") }
  end

  context 'with no measurement' do
    let(:measured) { nil }

    it('shows only the free space') do
      expect(text).to eq("no sizes yet\nfree  16 GB")
    end
  end
end
