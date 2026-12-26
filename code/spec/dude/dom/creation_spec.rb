require_relative '../../spec_helper'
require_relative '../../../lib/dude/dom/creation'

describe Dude::Dom::Creation do
  include RR::DSL

  let(:sut) { described_class.new(name, emoji, registry) }
  let(:name) { 'zulu' }
  let(:emoji) { '🦓' }
  let(:registry) { Object.new }
  let(:retired) { Object.new }
  let(:writer) { Object.new }
  let(:doms) { {} }
  let(:home) { '/fixture/home' }
  let(:dir) { '/fixture/home/dom' }
  let(:folder) { '/fixture/zulu' }
  let(:label) { '~/dom/zulu  🦓' }
  let(:row) { { 'label' => label, 'path' => folder } }

  before do
    stub(Dir).home { home }
    stub(Dir).pwd { folder }
    stub(registry).retired { retired }
    stub(retired).doms { doms }
    stub(FileUtils).mkdir_p(dir)
    stub(File).symlink
    stub(Dude::Dudes::Roster).new { writer }
    stub(writer).add
  end

  describe '#call' do
    it 'makes the dom folder when there is none' do
      mock(FileUtils).mkdir_p(dir)
      sut.call
    end

    it 'links the name to the folder' do
      mock(File).symlink(folder, "#{dir}/zulu")
      sut.call
    end

    it 'links the name with its emoji to the name' do
      mock(File).symlink('zulu', "#{dir}/zulu  🦓")
      sut.call
    end

    it 'adds the dom with its label and path to the doms' do
      mock(writer).add('doms', 'zulu', row)
      sut.call
    end

    it 'prints the made dom with its emoji' do
      expect { sut.call }.to output("made: 🦓 zulu\n").to_stdout
    end

    context 'when the emoji has two code points' do
      let(:name) { 'wren' }
      let(:emoji) { "🏝\uFE0F" }
      let(:label) { "~/dom/wren  🏝\uFE0F" }

      it 'keeps the emoji in the link' do
        mock(File).symlink('wren', "#{dir}/wren  🏝\uFE0F")
        sut.call
      end

      it 'keeps the emoji in the label' do
        mock(writer).add('doms', 'wren', row)
        sut.call
      end
    end

    context 'when the roster has the dom' do
      let(:doms) { { 'zulu' => { 'label' => '~/dom/zulu' } } }

      it 'prints that the dom is there and exits 1' do
        expect do
          expect { sut.call }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output("failed: zulu is there already\n").to_stdout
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
