require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dom/jobs/label'

describe Dude::Dom::Jobs::Label do
  include RR::DSL

  let(:sut) { described_class.new(dom, registry) }
  let(:dom) { 'zoo' }
  let(:registry) { Object.new }
  let(:doms) { {} }

  before { stub(registry).doms { doms } }

  describe 'label with a tilde' do
    let(:doms) { { 'zoo' => { 'label' => '~/dom/zoo🦁' } } }

    it 'expands the tilde to the absolute path' do
      expect(sut.call).to eq(File.join(Dir.home, 'dom/zoo🦁'))
    end
  end
end
