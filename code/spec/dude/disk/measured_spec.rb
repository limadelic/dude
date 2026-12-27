require_relative '../../spec_helper'
require_relative '../../../lib/dude/disk/measured'

describe Dude::Disk::Measured do
  include RR::DSL

  let(:at) { Time.local(2026, 12, 5, 14, 5) }
  let(:totals) { { claude: 100.92, tmp: 271.28 } }
  let(:text) { JSON.generate(last: { at: at.to_i, totals: totals }) }
  let(:measured) { described_class.new(text) }
  let(:sizes) { { 'dude' => 101, 'tmp' => 271 } }

  it('rounds to whole GB') { expect(measured.sizes).to eq(sizes) }

  it('has no note at two hours') do
    expect(measured.note(at + 7200)).to be_nil
  end

  it('tells its time after two hours') do
    expect(measured.note(at + 7201)).to eq('measured Dec 5 14:05')
  end

  describe 'load' do
    let(:path) { described_class.path }

    context 'with a file' do
      before { mock(File).read(path) { text } }

      it('reads it') { expect(described_class.load.sizes).to eq(sizes) }
    end

    context 'with no file' do
      before { mock(File).read(path) { raise Errno::ENOENT } }

      it('is nothing') { expect(described_class.load).to be_nil }
    end
  end
end
