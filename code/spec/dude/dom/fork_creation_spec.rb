require_relative '../../spec_helper'
require_relative '../../../lib/dude/dom/fork_creation'

describe Dude::Dom::ForkCreation do
  include RR::DSL

  let(:sut) { described_class.new('fig ⑂ feat', registry, folder, roster) }
  let(:registry) { Object.new }
  let(:retired) { Object.new }
  let(:folder) { Object.new }
  let(:roster) { Object.new }
  let(:parents) do
    { 'fig' => { 'label' => '~/dom/fig🍐', 'path' => '~/dom/fig' } }
  end

  before do
    stub(registry).doms { parents }
    stub(registry).retired { retired }
    stub(retired).doms { doms }
  end

  describe '#call' do
    context 'when the name is free' do
      let(:doms) { {} }
      let(:label) { '~/dom/fig ⑂ feat' }
      let(:row) do
        { 'label' => label, 'path' => '~/dom/fig', 'parent' => 'fig' }
      end

      before do
        stub(folder).link
        stub(roster).add
      end

      describe 'the link and the row' do
        before do
          mock(folder).link([['fig', 'fig ⑂ feat']]).ordered
          mock(roster).add('doms', 'fig ⑂ feat', row).ordered
        end

        it('links to the parent, then adds the row') { sut.call }
      end

      it 'prints the made fork with no icon' do
        expect { sut.call }.to output("made: fig ⑂ feat\n").to_stdout
      end
    end

    context 'when the name is there already' do
      let(:doms) { { 'fig ⑂ feat' => { 'label' => '~/dom/fig ⑂ feat' } } }
      let(:ended) { raise_error(SystemExit) { expect(_1.status).to eq(1) } }
      let(:said) { output("failed: fig ⑂ feat is there already\n").to_stdout }

      before do
        dont_allow(folder).link
        dont_allow(roster).add
      end

      it('says that it is there') { expect { sut.call }.to ended.and(said) }
    end

    context 'with no roster given' do
      let(:doms) { {} }
      let(:sut) { described_class.new('fig ⑂ feat', registry, folder) }
      let(:default) { Object.new }

      before do
        stub(folder).link
        stub(default).add
        mock(Dude::Dudes::Roster).new { default }
      end

      it('takes the default roster') { sut.call }
    end
  end
end
