require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/section/global_part'

module Dude
  module Local
    describe Section::GlobalPart do
      let(:global) { Object.new }
      let(:rules) { %w[rules] }
      let(:found) { true }
      let(:body) { ["# rules\n", "- keep: wet soil\n", "- names: one\n"] }
      let(:sut) { described_class.new(rules, local, global) }
      let(:all) { body[1..] }
      let(:one) { ["- names: one\n"] }

      before do
        stub(global).section?(rules, whole: true) { found }
        stub(global).take(rules) { [nil, body] }
      end

      describe '#lines' do
        context 'when the local has no key of the global' do
          let(:local) { ["- food: no fish\n"] }

          it('keeps the lines') { expect(sut.lines).to eq(all) }
        end

        context 'when the local has a key of the global' do
          let(:local) { ["- keep: dry soil\n"] }

          it('drops that key') { expect(sut.lines).to eq(one) }
        end

        context 'when the local has every key of the global' do
          let(:local) { ["- keep: dry\n", "- names: two\n"] }

          it('gives no lines') { expect(sut.lines).to eq([]) }
        end

        context 'when the local is empty' do
          let(:local) { [] }

          it('keeps all') { expect(sut.lines).to eq(all) }
        end

        context 'when a rule of the global has rows under it' do
          let(:body) { ["- keep: wet soil\n", "  dry too\n", "- names: one\n"] }
          let(:local) { ["- names: two\n"] }

          it('keeps the rows with their rule') do
            expect(sut.lines).to eq(body[0..1])
          end
        end

        context 'when the local has the key of a rule with rows' do
          let(:body) { ["- keep: wet soil\n", "  dry too\n", "- names: one\n"] }
          let(:local) { ["- keep: dry\n"] }

          it('drops the rows with the rule') { expect(sut.lines).to eq(one) }
        end

        context 'when the global has no such section' do
          let(:local) { [] }
          let(:found) { false }

          it('gives no lines') { expect(sut.lines).to eq([]) }
        end
      end
    end
  end
end
