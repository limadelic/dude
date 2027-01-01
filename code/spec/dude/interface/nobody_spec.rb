require_relative '../../spec_helper'
require_relative '../../../lib/dude/interface/nobody'

module Dude
  module Interface
    describe Nobody do
      let(:sut) { described_class.new(known, yes: yes) }
      let(:known) { Object.new }
      let(:yes) { Object.new }
      let(:removed) { [] }

      before do
        stub(known).names { names }
        stub(known).removed { removed }
      end

      describe '#none?' do
        context 'with no names' do
          let(:names) { [] }

          it('is none') { expect(sut.none?).to be true }
        end

        context 'with a name' do
          let(:names) { ['plum'] }

          it('is not none') { expect(sut.none?).to be false }
        end

        context 'with only a removed dude' do
          let(:names) { [] }
          let(:removed) { ['walter'] }

          it('is not none') { expect(sut.none?).to be false }
        end
      end

      describe '#list_text' do
        let(:names) { ['walter'] }
        let(:removed) { ['walter'] }

        it('says yolo') { expect(sut.list_text).to eq Nobody::YOLO }

        context 'with a dude that is not removed' do
          let(:names) { ['plum'] }

          it('is empty') { expect(sut.list_text).to eq '' }
        end

        context 'with no dudes at all' do
          let(:names) { [] }
          let(:removed) { [] }

          before { stub(yes).yes? { true } }

          it('says to make one') { expect(sut.list_text).to eq Nobody::TEXT }
        end
      end

      describe '#text' do
        let(:names) { [] }

        context 'with the yes' do
          before { stub(yes).yes? { true } }

          it('says to make one') { expect(sut.text).to eq Nobody::TEXT }
        end

        context 'without the yes' do
          before { stub(yes).yes? { false } }

          it('says to start with yolo') do
            expect(sut.text).to eq Nobody::YOLO
          end
        end
      end
    end
  end
end
