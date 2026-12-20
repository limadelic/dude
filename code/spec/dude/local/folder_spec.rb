require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/folder'

describe Dude::Local::Folder do
  include RR::DSL

  let(:sut) { described_class.new(name) }
  let(:name) { 'moss' }
  let(:registry) { Object.new }
  let(:roster) { {} }
  let(:doms) { {} }
  let(:existing) { [] }
  let(:dom_path) { '/fixture/dom/bay' }
  let(:silos) { "#{dom_path}/.claude/silos" }

  before do
    stub(Dude::Transcript::SiloRegistry).new { registry }
    stub(registry).load
    stub(registry).roster { roster }
    stub(registry).doms { doms }
    stub(File).exist?(anything) { false }
    existing.each { |file| stub(File).exist?(file) { true } }
  end

  describe '#path of a don of its dom' do
    let(:name) { 'bay' }
    let(:roster) do
      {
        'bay' => { 'type' => 'core', 'dom' => 'bay', 'home' => '/fixture/bay' }
      }
    end
    let(:doms) { { 'bay' => { 'path' => dom_path, 'don' => 'bay' } } }

    context 'when the local is in the dom path' do
      let(:existing) { ["#{dom_path}/CLAUDE.local.md"] }

      it 'takes the dom path' do
        expect(sut.path).to eq(dom_path)
      end
    end

    context 'when the local is in the home but not the dom path' do
      let(:existing) { ['/fixture/bay/CLAUDE.local.md'] }

      it 'takes the home' do
        expect(sut.path).to eq('/fixture/bay')
      end
    end

    context 'when the local is only in the silo dir' do
      let(:existing) { ["#{silos}/bay/CLAUDE.local.md"] }

      it 'takes the silo dir' do
        expect(sut.path).to eq("#{silos}/bay")
      end
    end

    context 'when the local is in both the home and the dom path' do
      let(:existing) do
        ['/fixture/bay/CLAUDE.local.md', "#{dom_path}/CLAUDE.local.md"]
      end

      it 'takes the home' do
        expect(sut.path).to eq('/fixture/bay')
      end
    end

    context 'when no local exists' do
      it 'takes the home' do
        expect(sut.path).to eq('/fixture/bay')
      end
    end
  end

  describe '#path of a silo of a dom with no path' do
    let(:name) { 'pine.oak' }
    let(:roster) do
      {
        'pine.oak' => {
          'type' => 'core', 'dom' => 'pine', 'home' => '/fixture/pine.oak'
        }
      }
    end
    let(:doms) { { 'pine' => {} } }

    it 'takes the home' do
      expect(sut.path).to eq('/fixture/pine.oak')
    end
  end

  describe '#path of an idol of a dom with no path' do
    let(:name) { 'pine.oak' }
    let(:roster) do
      {
        'pine.oak' => {
          'type' => 'idol', 'dom' => 'pine', 'home' => '/fixture/pine.oak'
        }
      }
    end
    let(:doms) { { 'pine' => {} } }

    it 'takes no path, as with no local' do
      expect(sut.path).to be_nil
    end
  end

  describe '#path of a fork of a don' do
    let(:name) { 'bay ⑂ zim' }
    let(:roster) do
      {
        'bay' => { 'type' => 'core', 'dom' => 'bay', 'home' => '/fixture/bay' },
        'bay ⑂ zim' => { 'parent' => 'bay', 'fork' => 'zim' }
      }
    end
    let(:doms) { { 'bay' => { 'path' => dom_path, 'don' => 'bay' } } }
    let(:existing) { ["#{dom_path}/CLAUDE.local.md"] }

    it 'takes the folder where the parent local is found' do
      expect(sut.path).to eq(dom_path)
    end

    context 'when the parent local is in both the home and the dom path' do
      let(:existing) do
        ['/fixture/bay/CLAUDE.local.md', "#{dom_path}/CLAUDE.local.md"]
      end

      it 'takes the home' do
        expect(sut.path).to eq('/fixture/bay')
      end
    end
  end

  describe '#path of a fork of a solo' do
    let(:name) { 'moss ⑂ zim' }
    let(:roster) do
      {
        'moss' => {
          'type' => 'solo', 'dom' => 'bay', 'home' => '/fixture/moss'
        },
        'moss ⑂ zim' => { 'parent' => 'moss', 'fork' => 'zim' }
      }
    end
    let(:doms) { { 'bay' => { 'path' => dom_path } } }
    let(:existing) { ['/fixture/moss/CLAUDE.local.md'] }

    it 'takes the folder where the parent local is found' do
      expect(sut.path).to eq('/fixture/moss')
    end
  end

  describe '#path of a solo or core that is not a don' do
    let(:name) { 'moss' }
    let(:roster) do
      {
        'moss' => {
          'type' => 'solo', 'dom' => 'bay', 'home' => '/fixture/moss'
        }
      }
    end
    let(:doms) { { 'bay' => { 'path' => dom_path } } }

    context 'when the local is in the home' do
      let(:existing) { ['/fixture/moss/CLAUDE.local.md'] }

      it 'takes the home' do
        expect(sut.path).to eq('/fixture/moss')
      end
    end

    context 'when the local is only in the dom silo dir' do
      let(:existing) { ["#{silos}/moss/CLAUDE.local.md"] }

      it 'takes the dom silo dir' do
        expect(sut.path).to eq("#{silos}/moss")
      end
    end

    context 'when no local exists' do
      it 'takes the home' do
        expect(sut.path).to eq('/fixture/moss')
      end
    end
  end

  describe '#path of an idol' do
    let(:name) { 'bay.oak' }
    let(:roster) do
      { 'bay.oak' => { 'type' => 'idol', 'dom' => 'bay', 'home' => '/bob' } }
    end
    let(:doms) { { 'bay' => { 'path' => dom_path } } }

    context 'when the local is in the role silo dir' do
      let(:existing) { ["#{silos}/oak/CLAUDE.local.md"] }

      it 'takes the role silo dir' do
        expect(sut.path).to eq("#{silos}/oak")
      end
    end

    context 'when the local is in the full name silo dir' do
      let(:existing) { ["#{silos}/bay.oak/CLAUDE.local.md"] }

      it 'takes the full name silo dir' do
        expect(sut.path).to eq("#{silos}/bay.oak")
      end
    end

    context 'when no local exists' do
      it 'takes the role silo dir' do
        expect(sut.path).to eq("#{silos}/oak")
      end
    end

    context 'when the local is in the home of the idol' do
      let(:existing) { ['/bob/CLAUDE.local.md'] }

      it 'takes the role silo dir' do
        expect(sut.path).to eq("#{silos}/oak")
      end
    end
  end

  describe '#path of a persona idol' do
    let(:name) { 'lark' }
    let(:roster) do
      {
        'lark' => {
          'type' => 'idol', 'dom' => 'bay', 'home' => '/fixture/personas/lark'
        }
      }
    end
    let(:doms) { { 'bay' => { 'path' => dom_path } } }

    context 'when the local is in the home' do
      let(:existing) { ['/fixture/personas/lark/CLAUDE.local.md'] }

      it 'takes the home' do
        expect(sut.path).to eq('/fixture/personas/lark')
      end
    end

    context 'when no local exists' do
      it 'takes the home' do
        expect(sut.path).to eq('/fixture/personas/lark')
      end
    end
  end

  describe '#path of a session not in silos.json' do
    let(:name) { 'nobody' }

    it 'is nil' do
      expect(sut.path).to be_nil
    end
  end

  describe '#path of a fork whose parent is not in silos.json' do
    let(:name) { 'nobody ⑂ zim' }

    it 'is nil' do
      expect(sut.path).to be_nil
    end
  end

  describe '#other_paths' do
    let(:name) { 'moss' }
    let(:roster) do
      {
        'moss' => { 'type' => 'solo', 'home' => '/fixture/moss' },
        'oak' => { 'type' => 'solo', 'home' => '/fixture/oak' },
        'moss ⑂ fern' => { 'parent' => 'moss', 'fork' => 'fern' },
        'elm' => { 'type' => 'solo' }
      }
    end

    it 'lists the local of every other silo, not forks, not itself' do
      expect(sut.other_paths).to eq(['/fixture/oak/CLAUDE.local.md'])
    end
  end
end
