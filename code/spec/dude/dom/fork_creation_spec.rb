require_relative '../../spec_helper'
require_relative '../../../lib/dude/dom/fork_creation'

describe Dude::Dom::ForkCreation do
  include RR::DSL

  let(:sut) { described_class.new(name, registry) }
  let(:name) { 'fig ⑂ feat' }
  let(:registry) { Object.new }
  let(:retired) { Object.new }
  let(:writer) { Object.new }
  let(:doms) { {} }
  let(:parents) do
    { 'fig' => { 'label' => '~/dom/fig🍐', 'path' => '~/dev/fig' } }
  end
  let(:home) { '/fixture/home' }
  let(:dir) { '/fixture/home/dom' }
  let(:folder) { '/fixture/zulu' }
  let(:label) { '~/dom/fig ⑂ feat' }
  let(:row) { { 'label' => label, 'path' => '~/dev/fig', 'parent' => 'fig' } }

  before do
    stub(Dir).home { home }
    stub(Dir).pwd { folder }
    stub(registry).retired { retired }
    stub(registry).doms { parents }
    stub(retired).doms { doms }
    stub(FileUtils).mkdir_p(dir)
    stub(File).symlink
    stub(Dude::Silo::Roster).new { writer }
    stub(writer).add
  end

  describe '#call' do
    it 'makes the dom folder when there is none' do
      mock(FileUtils).mkdir_p(dir)
      sut.call
    end

    it 'links the fork name to the parent, and no other link' do
      dont_allow(File).symlink(folder, anything)
      mock(File).symlink('fig', "#{dir}/fig ⑂ feat")
      sut.call
    end

    it 'adds the fork with its label, parent path and parent to the doms' do
      mock(writer).add('doms', 'fig ⑂ feat', row)
      sut.call
    end

    it 'prints the made fork with the emoji of its parent' do
      expect { sut.call }.to output("made: 🍐 fig ⑂ feat\n").to_stdout
    end

    context 'when the name is there already' do
      let(:doms) { { 'fig ⑂ feat' => { 'label' => '~/dom/fig ⑂ feat' } } }

      it 'prints that the fork is there and exits 1' do
        expect do
          expect { sut.call }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output("failed: fig ⑂ feat is there already\n").to_stdout
      end

      it 'makes no link' do
        dont_allow(File).symlink
        expect { sut.call }.to raise_error(SystemExit)
      end

      it 'writes no row' do
        dont_allow(writer).add
        expect { sut.call }.to raise_error(SystemExit)
      end
    end
  end
end
