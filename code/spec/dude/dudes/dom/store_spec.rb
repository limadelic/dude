require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/dom/store'
require_relative '../../../../lib/dude/terminal'

module Dude
  module Dudes
    module Dom
      describe Store do
        let(:sut) { described_class.new(registry) }
        let(:registry) { Object.new }
        let(:alpha_path) { '/home/user/dev/alpha' }
        let(:dude_doms) do
          {
            'alpha' => {
              'label' => '~/dom/alpha🅰',
              'path' => alpha_path,
              'don' => 'alpha'
            },
            'beta' => { 'label' => "~/dom/beta🏝\uFE0F" }
          }
        end
        let(:beta_dom) { dude_doms['beta'] }
        let(:fork_dom) { { 'label' => '🌱 fig ⑂ feat' } }
        let(:key_dom) { { 'emoji' => '🍐', 'label' => '~/dom/fig🔴' } }
        let(:spaced_dom) { { 'label' => '~/dom/fig  🔴' } }
        let(:legacy_dom) { { 'label' => '~/dom/fig🔴⑂feat' } }
        let(:plain_dom) { { 'label' => 'plain' } }
        let(:removed_dom) { { 'label' => '🌳 elm', 'removed' => true } }
        let(:struck_elm) { "\e[2;9m🌳 elm\e[0m" }
        let(:forks) { ['fig', 'oak', 'fig ⑂ feat', 'fig ⑂ dew'] }
        let(:ordered) { ['fig', 'fig ⑂ dew', 'fig ⑂ feat', 'oak'] }
        let(:orphans) { ['oak', 'fig ⑂ feat', 'dew'] }
        let(:gone) { 'dom elm is removed' }
        let(:unknown) { 'unknown dom: x' }

        before do
          stub(registry).load
          stub(registry).all_doms { dude_doms }
          dont_allow(Files).exist?
          dont_allow(Files).write
        end

        describe '.emoji' do
          it 'leaves out the fork mark' do
            expect(described_class.emoji(fork_dom)).to eq('🌱')
          end

          it 'gives the emoji key when there is one' do
            expect(described_class.emoji(key_dom)).to eq('🍐')
          end

          it 'reads the icon of a label with a space' do
            expect(described_class.emoji(spaced_dom)).to eq('🔴')
          end

          it 'reads the icon of an old fork label' do
            expect(described_class.emoji(legacy_dom)).to eq('🔴')
          end
        end

        describe '.icon' do
          it 'gives no icon for a dom that is not listed' do
            expect(described_class.icon('nobody', {})).to eq('')
          end
        end

        describe '.order' do
          it 'puts each fork right after its parent, forks by name' do
            expect(described_class.order(forks)).to eq(ordered)
          end

          it 'keeps a fork whose parent is not listed in its place' do
            expect(described_class.order(orphans)).to eq(orphans)
          end
        end

        describe '.header' do
          let(:shown) { described_class.header(beta_dom, 'beta') }

          it 'puts the dom emoji before the text' do
            expect(shown).to eq "🏝\uFE0F beta"
          end

          it 'drops the space when the dom has no emoji' do
            expect(described_class.header(plain_dom, 'plain')).to eq('plain')
          end

          it 'strikes the header of a removed dom' do
            expect(described_class.header(removed_dom, 'elm')).to eq(struck_elm)
          end
        end

        describe '#load' do
          let(:fork_row) { sut.load.find { |dom| dom['name'] == 'fig ⑂ feat' } }

          it 'lists the doms of the roster' do
            expect(sut.load.map { |dom| dom['name'] }).to eq(%w[alpha beta])
          end

          it 'keeps the label that the roster gives' do
            expect(sut.load.first['label']).to eq('~/dom/alpha🅰')
          end

          it 'keeps the don that the roster gives' do
            expect(sut.load.first['don']).to eq('alpha')
          end

          it 'keeps the path that the roster gives' do
            expect(sut.load.first['path']).to eq(alpha_path)
          end

          it 'has no path when the roster gives only a label' do
            expect(sut.load.last['path']).to be_nil
          end

          context 'when a dom path starts with a tilde' do
            let(:dude_doms) do
              {
                'alpha' => {
                  'label' => '~/dom/alpha🅰', 'path' => '~/fig/alpha'
                }
              }
            end

            it 'gives the full path under the home' do
              expect(sut.load.first['path']).to eq "#{Spec::Home.dir}/fig/alpha"
            end
          end

          context 'when the roster is read again' do
            before { mock(registry).load.twice }

            it 'reads the roster on each load' do
              2.times { sut.load }
            end
          end

          context 'when a dom has a label and no path' do
            let(:dude_doms) { { 'delta' => { 'label' => '~/dom/delta🎳' } } }
            let(:delta_row) { sut.load.first }

            it 'keeps the emoji header' do
              expect(described_class.header(delta_row, 'delta')).to eq '🎳 delta'
            end
          end

          context 'when a dom has no path and no label' do
            let(:dude_doms) { { 'gamma' => {} } }

            it 'lists it with no path' do
              expect(sut.load.first['path']).to be_nil
            end

            it 'lists it by its name' do
              expect(sut.names).to eq(%w[gamma])
            end
          end

          context 'when a fork is listed before its parent' do
            let(:dude_doms) do
              {
                'fig ⑂ feat' => { 'label' => '🌱 fig ⑂ feat' },
                'oak' => { 'label' => '🌳 oak' },
                'fig' => { 'label' => '🔴 fig' }
              }
            end

            it 'lists the fork right after its parent' do
              expect(sut.names).to eq(['oak', 'fig', 'fig ⑂ feat'])
            end
          end

          context 'when a fork has no icon of its own' do
            let(:dude_doms) do
              {
                'fig' => { 'label' => '~/dom/fig  🔴' },
                'fig ⑂ feat' => { 'label' => '~/dom/fig ⑂ feat' }
              }
            end

            it 'gives the fork no icon' do
              expect(fork_row['emoji']).to eq('')
            end
          end

          context 'when a fork has its own icon' do
            let(:dude_doms) do
              {
                'fig' => { 'label' => '~/dom/fig  🔴' },
                'fig ⑂ feat' => { 'label' => '~/dom/fig ⑂ feat 🌱' }
              }
            end

            it 'gives the fork no icon even with its own' do
              expect(fork_row['emoji']).to eq('')
            end
          end

          context 'when the parent of a fork is removed' do
            let(:dude_doms) do
              {
                'fig' => { 'label' => '🔴 fig', 'removed' => true },
                'fig ⑂ feat' => { 'label' => '🌱 fig ⑂ feat' }
              }
            end

            it 'lists the fork marked removed' do
              expect(fork_row['removed']).to be(true)
            end
          end
        end

        describe '#on_home' do
          let(:home) { { 'label' => '~/dom/dude🎳', 'path' => '/fixture/home' } }

          before do
            stub(Jobs::Place).home? { |path| path == '/fixture/home' }
          end

          context 'when the folder is the home and a dom is on it' do
            before do
              stub(Env).here { '/fixture/home' }
              stub(registry).all_doms { dude_doms.merge('dude' => home) }
            end

            it('names the dom on the home') do
              expect(sut.on_home).to eq('dude')
            end
          end

          context 'when the folder is the home and no dom is on it' do
            before { stub(Env).here { '/fixture/home' } }

            it('names no dom') { expect(sut.on_home).to be_nil }
          end

          context 'when the folder is not the home' do
            before { stub(Env).here { '/fixture/elsewhere' } }

            it('names no dom') { expect(sut.on_home).to be_nil }
          end
        end

        describe '#known?' do
          it 'is true for a dom in the roster' do
            expect(sut.known?('beta')).to be(true)
          end

          it 'is false for an unknown dom' do
            expect(sut.known?('nobody')).to be(false)
          end

          context 'when the dom is removed' do
            let(:dude_doms) { { 'elm' => removed_dom } }

            it 'is true' do
              expect(sut.known?('elm')).to be(true)
            end
          end
        end

        describe '.new' do
          before { mock(Roster::Reader).new { registry } }

          it 'lists the doms of the default registry' do
            expect(described_class.new.names).to eq(%w[alpha beta])
          end
        end

        describe '#names' do
          it 'lists the dom names' do
            expect(sut.names).to eq(%w[alpha beta])
          end
        end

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
