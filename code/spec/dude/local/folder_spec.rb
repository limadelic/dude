require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/folder'

module Dude
  module Local
    describe Folder do
      let(:sut) { described_class.new(name) }
      let(:name) { 'moss' }
      let(:registry) { Object.new }
      let(:roster) { {} }
      let(:doms) { {} }
      let(:existing) { [] }
      let(:dom_path) { '/fixture/dom/bay' }
      let(:dudes) { "#{dom_path}/.claude/silos" }

      before do
        stub(Dudes::Roster::Reader).new { registry }
        mock(registry).load.at_least(1)
        stub(registry).roster { roster }
        stub(registry).doms { doms }
        stub(registry).all_doms { doms }
        stub(Files).exist?(anything) { false }
        existing.each { |file| stub(Files).exist?(file) { true } }
      end

      describe '#path of a don of its dom' do
        let(:name) { 'bay' }
        let(:roster) do
          {
            'bay' => {
              'type' => 'core', 'dom' => 'bay', 'home' => '/fixture/bay'
            }
          }
        end
        let(:doms) { { 'bay' => { 'path' => dom_path, 'don' => 'bay' } } }

        context 'when the local is in the dom path' do
          let(:existing) { ["#{dom_path}/CLAUDE.local.md"] }

          it 'takes the dom path' do
            expect(sut.path).to eq(dom_path)
          end
        end

        context 'when the dom path starts with a tilde' do
          let(:dom_path) { '~/bay' }
          let(:existing) { ['/fixture/home/bay/CLAUDE.local.md'] }

          before { stub(Env).home { '/fixture/home' } }

          it 'takes the expanded dom path' do
            expect(sut.path).to eq('/fixture/home/bay')
          end
        end

        context 'when the local is in the home but not the dom path' do
          let(:existing) { ['/fixture/bay/CLAUDE.local.md'] }

          it 'takes the home' do
            expect(sut.path).to eq('/fixture/bay')
          end
        end

        context 'when the local is only in the dude dir' do
          let(:existing) { ["#{dudes}/bay/CLAUDE.local.md"] }

          it 'takes the dude dir' do
            expect(sut.path).to eq("#{dudes}/bay")
          end
        end

        context 'when the local is in the dude dir and the dom path' do
          let(:existing) do
            ["#{dudes}/bay/CLAUDE.local.md", "#{dom_path}/CLAUDE.local.md"]
          end

          it('takes the dude dir') { expect(sut.path).to eq("#{dudes}/bay") }
        end

        context 'when the local is only in the dudes dir' do
          let(:existing) { ["#{dom_path}/.claude/dudes/bay/CLAUDE.local.md"] }

          it 'takes the dudes dir' do
            expect(sut.path).to eq("#{dom_path}/.claude/dudes/bay")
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

      describe '#path of a dude of a dom with no path' do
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

      describe '#path of a dude named like its dom, not the don' do
        let(:name) { 'bay.oak' }
        let(:roster) do
          {
            'bay.oak' => {
              'type' => 'core', 'dom' => 'bay', 'home' => '/fixture/bay.oak'
            }
          }
        end
        let(:doms) { { 'bay' => { 'path' => dom_path, 'don' => 'bay' } } }
        let(:existing) { ["#{dom_path}/CLAUDE.local.md"] }

        it('takes the home') { expect(sut.path).to eq('/fixture/bay.oak') }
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
            'bay' => {
              'type' => 'core', 'dom' => 'bay', 'home' => '/fixture/bay'
            },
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

      describe '#path of a fork of a core in the scratch folder' do
        let(:name) { 'moss ⑂ zim' }
        let(:roster) do
          { 'moss ⑂ zim' => { 'parent' => 'moss', 'fork' => 'zim' } }
        end
        let(:trash) { Object.new }
        let(:existing) { ['/fixture/moss/CLAUDE.local.md'] }

        before do
          stub(Dudes::Sleep::Trash::Rows).new { trash }
          stub(trash).row('moss') do
            { 'type' => 'solo', 'home' => '/fixture/moss' }
          end
        end

        it 'takes the folder where the local of the core is found' do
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

        context 'when the local is only in the dom dude dir' do
          let(:existing) { ["#{dudes}/moss/CLAUDE.local.md"] }

          it 'takes the dom dude dir' do
            expect(sut.path).to eq("#{dudes}/moss")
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
          {
            'bay.oak' => { 'type' => 'idol', 'dom' => 'bay', 'home' => '/bob' }
          }
        end
        let(:doms) { { 'bay' => { 'path' => dom_path } } }

        context 'when the local is in the role dude dir' do
          let(:existing) { ["#{dudes}/oak/CLAUDE.local.md"] }

          it 'takes the role dude dir' do
            expect(sut.path).to eq("#{dudes}/oak")
          end
        end

        context 'when the local is in the full name dude dir' do
          let(:existing) { ["#{dudes}/bay.oak/CLAUDE.local.md"] }

          it 'takes the full name dude dir' do
            expect(sut.path).to eq("#{dudes}/bay.oak")
          end
        end

        context 'when no local exists' do
          it 'takes the role dude dir' do
            expect(sut.path).to eq("#{dudes}/oak")
          end
        end

        context 'when the local is in the home of the idol' do
          let(:existing) { ['/bob/CLAUDE.local.md'] }

          it 'takes the role dude dir' do
            expect(sut.path).to eq("#{dudes}/oak")
          end
        end
      end

      describe '#path of a persona idol' do
        let(:name) { 'lark' }
        let(:roster) do
          {
            'lark' => {
              'type' => 'idol', 'dom' => 'bay',
              'home' => '/fixture/personas/lark'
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

      describe '#path of two idols of one role in two doms' do
        let(:roster) do
          {
            'reef.sage' => {
              'type' => 'idol', 'dom' => 'reef', 'home' => '/bob'
            },
            'dune.sage' => {
              'type' => 'idol', 'dom' => 'dune', 'home' => '/bob'
            }
          }
        end
        let(:doms) do
          {
            'reef' => { 'path' => '/fixture/reef' },
            'dune' => { 'path' => '/fixture/dune' }
          }
        end
        let(:existing) do
          [
            '/fixture/reef/.claude/silos/sage/CLAUDE.local.md',
            '/fixture/dune/.claude/silos/sage/CLAUDE.local.md'
          ]
        end

        context 'with the reef idol' do
          let(:name) { 'reef.sage' }

          it 'takes the reef dom dir' do
            expect(sut.path).to eq('/fixture/reef/.claude/silos/sage')
          end
        end

        context 'with the dune idol' do
          let(:name) { 'dune.sage' }

          it 'takes the dune dom dir' do
            expect(sut.path).to eq('/fixture/dune/.claude/silos/sage')
          end
        end
      end

      describe '#path from the known rows' do
        let(:name) { 'moss' }
        let(:roster) { {} }
        let(:doms) { { 'bay' => { 'path' => dom_path } } }
        let(:known) do
          {
            'moss' => {
              'type' => 'solo', 'dom' => 'bay', 'home' => '/fixture/moss'
            }
          }
        end
        let(:folder) { described_class.new(name, registry, known: true) }

        before { stub(registry).known_rows { known } }

        it 'takes the home of a known row' do
          expect(folder.path).to eq('/fixture/moss')
        end
      end

      describe '#path of a don of a dom with no path' do
        let(:name) { 'bay' }
        let(:roster) do
          {
            'bay' => {
              'type' => 'core', 'dom' => 'bay', 'home' => '/fixture/bay'
            }
          }
        end
        let(:doms) { { 'bay' => {} } }

        it 'takes the home' do
          expect(sut.path).to eq('/fixture/bay')
        end
      end

      describe '#path of a core with no dom' do
        let(:name) { 'moss' }
        let(:roster) do
          { 'moss' => { 'type' => 'core', 'home' => '/fixture/moss' } }
        end

        it 'takes the home' do
          expect(sut.path).to eq('/fixture/moss')
        end
      end

      describe '#path of a session not in the roster' do
        let(:name) { 'nobody' }

        it 'is nil' do
          expect(sut.path).to be_nil
        end
      end

      describe '#path of a fork whose parent is not in the roster' do
        let(:name) { 'nobody ⑂ zim' }

        it 'is nil' do
          expect(sut.path).to be_nil
        end
      end
    end
  end
end
