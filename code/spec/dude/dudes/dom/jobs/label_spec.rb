require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/dom/jobs/label'

module Dude
  module Dudes
    module Dom
      module Jobs
        describe Label do
          let(:sut) { described_class.new(dom, registry) }
          let(:dom) { 'zoo' }
          let(:registry) { Object.new }
          let(:doms) { {} }
          let(:path) { '/fixture/home/dom/zoo🦁' }
          let(:text) { 'no label for zoo' }

          before do
            stub(registry).doms { doms }
            stub(Env).expand('~/dom/zoo🦁') { path }
          end

          def label
            sut.call
          end

          context 'with a label that has a tilde' do
            let(:doms) { { 'zoo' => { 'label' => '~/dom/zoo🦁' } } }

            it('expands a tilde label') { expect(label).to eq(path) }
          end

          context 'with a second dom that has its own label' do
            let(:dom) { 'oak' }
            let(:oak_path) { '/fixture/home/dom/oak🌳' }
            let(:doms) do
              {
                'zoo' => { 'label' => '~/dom/zoo🦁' },
                'oak' => { 'label' => '~/dom/oak🌳' }
              }
            end

            before { stub(Env).expand('~/dom/oak🌳') { oak_path } }

            it('expands its own label') { expect(label).to eq(oak_path) }
          end

          context 'with a dom that is not known' do
            it('raises for no dom') do
              expect { label }.to raise_error(Unknown, text)
            end
          end

          context 'with a nil label' do
            let(:doms) { { 'zoo' => { 'label' => nil } } }

            it('raises for nil label') do
              expect { label }.to raise_error(Unknown, text)
            end
          end
        end
      end
    end
  end
end
