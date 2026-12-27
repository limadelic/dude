require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/json'

describe Dude::Helpers::Json do
  include RR::DSL

  let(:sut) { Object.new.extend(described_class) }
  let(:path) { '/tmp/made/ham.json' }

  context 'when the file is good' do
    before { stub(File).read(path, encoding: Encoding::UTF_8) { '{"ham":1}' } }

    it('gives its hash') { expect(sut.read_json(path)).to eq('ham' => 1) }
  end

  context 'when the JSON is broken' do
    before { stub(File).read(path, encoding: Encoding::UTF_8) { '{"ham":' } }

    it('gives nil for broken JSON') { expect(sut.read_json(path)).to be_nil }
  end

  context 'when the file is missing' do
    before do
      stub(File).read(path, encoding: Encoding::UTF_8) { raise Errno::ENOENT }
    end

    it('gives nil for a missing file') { expect(sut.read_json(path)).to be_nil }
  end
end
