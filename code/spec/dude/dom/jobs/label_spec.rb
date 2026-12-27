require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dom/jobs/label'

describe Dude::Dom::Jobs::Label do
  include RR::DSL

  let(:sut) { described_class.new(dom, registry) }
  let(:dom) { 'zoo' }
  let(:registry) { Object.new }
  let(:doms) { {} }
  let(:path) { '/fixture/home/dom/zoo🦁' }
  let(:error) { Dude::Dom::Unknown }
  let(:text) { 'dom error: no label for zoo' }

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
    it('raises for no dom') { expect { label }.to raise_error(error, text) }
  end

  context 'with a nil label' do
    let(:doms) { { 'zoo' => { 'label' => nil } } }

    it('raises for nil label') { expect { label }.to raise_error(error, text) }
  end
end
