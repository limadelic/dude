require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/roster/source'

module Dude
  module Dudes
    describe Roster::Source do
      let(:path) { '/roster/silos.json' }
      let(:sut) { described_class.new(path) }
      let(:text) { '{"silos": {"alpha": {"id": "uuid-alpha"}}}' }
      let(:data) { { 'silos' => { 'alpha' => { 'id' => 'uuid-alpha' } } } }

      describe '#read' do
        context 'when the file is missing' do
          before { stub(Files).text(path) { nil } }

          it('gives an empty roster') { expect(sut.read).to eq({}) }
        end

        context 'when the read fails' do
          before { stub(Files).text(path) { raise Files::Refused } }

          it('gives an empty roster') { expect(sut.read).to eq({}) }
        end

        context 'when the file is there' do
          before { stub(Files).text(path) { text } }

          it('gives the data of the file') { expect(sut.read).to eq(data) }
        end

        context 'when the JSON is bad' do
          before { stub(Files).text(path) { '{' } }

          it('gives an empty roster') { expect(sut.read).to eq({}) }
        end

        { 'an array' => '[]', 'null' => 'null' }.each do |kind, json|
          context "when the JSON is #{kind}" do
            before { stub(Files).text(path) { json } }

            it('gives an empty roster') { expect(sut.read).to eq({}) }
          end
        end
      end
    end
  end
end
