require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dom/jobs/label'

module Dude
  module Dom
    module Jobs
      describe Label do
        let(:sut) { described_class.new(dom, registry) }
        let(:dom) { 'zoo' }
        let(:registry) { Object.new }
        let(:doms) { {} }
        let(:path) { '/fixture/home/dom/zoo🦁' }
        let(:error) { Unknown }
        let(:text) { 'no label for zoo' }

        before do
          stub(registry).doms { doms }
          stub(File).expand_path('~/dom/zoo🦁') { path }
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

          before { stub(File).expand_path('~/dom/oak🌳') { oak_path } }

          it('expands its own label') { expect(label).to eq(oak_path) }
        end

        context 'with a dom that is not known' do
          it('raises for no dom') do
            expect { label }.to raise_error(error, text)
          end
        end

        context 'with a nil label' do
          let(:doms) { { 'zoo' => { 'label' => nil } } }

          it('raises for nil label') do
            expect { label }.to raise_error(error, text)
          end
        end
      end
    end
  end
end
