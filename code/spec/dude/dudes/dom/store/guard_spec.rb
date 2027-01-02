require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/dom/store'
require_relative '../../../../../lib/dude/terminal'
require_relative '../../../../examples/store_stubs'

module Dude
  module Dudes
    module Dom
      describe Store do
        include_context 'with the doms of the store'

        let(:removed_dom) { { 'label' => '🌳 elm', 'removed' => true } }
        let(:gone) { 'dom elm is removed' }
        let(:unknown) { 'unknown dom: x' }

        def exit_one
          having_attributes(status: 1)
        end

        describe '#open!' do
          context 'when the dom is removed' do
            let(:dude_doms) { { 'elm' => removed_dom } }

            it 'aborts with exit 1' do
              expect { sut.open!('elm') }.to raise_error(exit_one)
            end

            it 'names the removed dom' do
              expect { sut.open!('elm') }.to raise_error(Refusal, gone)
            end
          end

          context 'when the dom is open' do
            before { dont_allow(Terminal).warn }

            it('returns quietly for an open dom') { sut.open!('alpha') }
          end
        end

        describe '#verify!' do
          it 'aborts with exit 1 for an unknown dom' do
            expect { sut.verify!('x') }.to raise_error(exit_one)
          end

          it 'names the unknown dom' do
            expect { sut.verify!('x') }.to raise_error(Refusal, unknown)
          end

          context 'when the dom is known' do
            before { dont_allow(Terminal).warn }

            it('returns quietly for a known dom') { sut.verify!('alpha') }
          end
        end
      end
    end
  end
end
