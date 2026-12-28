require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/roster/store'

module Dude
  module Dudes
    class Roster
      describe Store do
        let(:sut) { described_class.new(path) }
        let(:path) { '/fig/roster.json' }
        let(:data) { { 'dudes' => { 'oak⑂🦦' => {} }, 'doms' => {} } }
        let(:text) { <<~JSON.chomp }
          {
            "silos": {
              "oak⑂🦦": {}
            },
            "doms": {}
          }
        JSON

        describe '#read' do
          before { stub(Files).found { |*call| ascii(*call) } }

          def ascii(_path, options = {})
            text.dup.force_encoding(options.fetch(:encoding, 'US-ASCII'))
          end

          it('reads UTF-8 in a C locale') { expect(sut.read).to eq(data) }
        end

        describe '#read with no file' do
          let(:data) { { 'doms' => {}, 'dudes' => {} } }

          before { stub(Files).found { nil } }

          it('gives two empty groups') { expect(sut.read).to eq(data) }
        end

        describe '#read with a file that cannot be read' do
          before { stub(Files).found { raise Files::Refused } }

          it('raises') { expect { sut.read }.to raise_error(Files::Refused) }
        end

        describe '#read with the dudes key' do
          let(:text) { '{"dudes": {"oak⑂🦦": {}}, "doms": {}}' }

          before { stub(Files).found { text } }

          it('reads the rows as dudes') { expect(sut.read).to eq(data) }
        end

        describe '#read then save' do
          let(:saved) { <<~JSON.chomp }
            {
              "dudes": {
                "oak⑂🦦": {}
              },
              "doms": {}
            }
          JSON

          before do
            stub(Files).found { text }
            stub(Files).mkdir_p
            mock(Files).replace(path, saved)
          end

          it('saves an old key roster as dudes') { sut.save(sut.read) }
        end

        describe '#save' do
          let(:text) { <<~JSON.chomp }
            {
              "dudes": {
                "oak⑂🦦": {}
              },
              "doms": {}
            }
          JSON

          before do
            mock(Files).mkdir_p('/fig').ordered
            mock(Files).replace(path, text).ordered
          end

          it('replaces the roster with the saved text') { sut.save(data) }
        end

        describe '#discard' do
          before { stub(Files).mktmpdir { '/plum' } }

          after { sut.discard }

          it('moves the file away') { mock(Files).mv(path, '/plum') }
        end
      end
    end
  end
end
