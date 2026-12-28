require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/json'

module Dude
  module Helpers
    describe Json do
      let(:sut) { Object.new.extend(described_class) }
      let(:path) { '/tmp/made/ham.json' }

      context 'when the file is good' do
        before { stub(files).text(path, encoding: 'UTF-8') { '{"ham":1}' } }

        it('gives its hash') { expect(sut.read_json(path)).to eq('ham' => 1) }
      end

      context 'when the JSON is broken' do
        before { stub(files).text(path, encoding: 'UTF-8') { '{"ham":' } }

        it('gives nil for broken JSON') do
          expect(sut.read_json(path)).to be_nil
        end
      end

      context 'when the file is missing' do
        before do
          stub(files).text(path, encoding: 'UTF-8') { nil }
        end

        it('gives nil for a missing file') do
          expect(sut.read_json(path)).to be_nil
        end
      end
    end
  end
end
