require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/roster/reader'

module Dude
  module Dudes
    describe Roster::Reader do
      let(:file) { stub!.read.with_no_args { data }.subject }
      let(:sut) { described_class.new(saved: file) }
      let(:reg) { sut.tap(&:load) }
      let(:retired) { sut.retired }
      let(:names) { %w[alpha beta alpha.kent] }
      let(:data) do
        {
          'silos' => {
            'alpha' => {
              'id' => 'uuid-a', 'dom' => 'alpha', 'home' => '/a', 'emoji' => '🤠'
            },
            'beta' => { 'id' => 'uuid-b', 'dom' => 'alpha', 'home' => '/b' },
            'alpha.kent' => {
              'id' => 'uuid-g',
              'dom' => 'alpha',
              'home' => '/g'
            }
          }
        }
      end

      describe '#load' do
        it('loads the dudes') { expect(reg.roster.keys).to eq(names) }

        context 'with the dudes key' do
          let(:data) { { 'dudes' => { 'alpha' => {} } } }

          it('loads the dudes') { expect(reg.roster.keys).to eq(%w[alpha]) }
        end
      end

      describe '#dude_id' do
        it('gives the id') { expect(reg.dude_id('alpha')).to eq('uuid-a') }
        it('gives the other id') { expect(reg.dude_id('beta')).to eq('uuid-b') }
        it('gives nil for unknown') { expect(reg.dude_id('x')).to be_nil }

        context 'with an empty registry' do
          let(:data) { { 'silos' => {} } }

          it('gives nil') { expect(reg.dude_id('alpha')).to be_nil }
        end
      end

      describe '#emoji' do
        it('gives the emoji') { expect(reg.emoji('alpha')).to eq('🤠') }
        it('gives nil without emoji') { expect(reg.emoji('beta')).to be_nil }
        it('gives nil for unknown') { expect(reg.emoji('x')).to be_nil }

        context 'with an empty registry' do
          let(:data) { { 'silos' => {} } }

          it('gives nil') { expect(reg.emoji('alpha')).to be_nil }
        end
      end

      describe '#roster' do
        it('is empty before load') { expect(sut.roster).to eq({}) }
        it('holds the dude names') { expect(reg.roster.keys).to eq(names) }
        it('holds the dude rows') do
          expect(reg.roster['beta']['home']).to eq('/b')
        end
      end

      describe '#doms' do
        let(:data) { { 'silos' => {}, 'doms' => { 'alpha' => {} } } }

        it('is empty before load') { expect(sut.doms).to eq({}) }
        it('gives the doms') { expect(reg.doms).to eq('alpha' => {}) }
      end

      describe '#all_doms' do
        it('is empty before load') { expect(sut.all_doms).to eq({}) }
      end

      describe '#removed_rows' do
        it('is empty before load') { expect(sut.removed_rows).to eq({}) }
      end

      describe '#trashed' do
        let(:rows) { Object.new }

        before do
          stub(Sleep::Trash::Rows).new { rows }
          stub(rows).names { ['otter'] }
        end

        it('gives the names in the trash') do
          expect(sut.trashed).to eq(['otter'])
        end
      end

      describe '#trashed_rows' do
        let(:rows) { Object.new }

        before do
          stub(Sleep::Trash::Rows).new { rows }
          stub(rows).rows { [{ 'name' => 'otter', 'roster' => dude }] }
        end

        let(:dude) { { 'dom' => 'sun' } }

        it('gives each trashed name with its roster row') do
          expect(sut.trashed_rows).to eq('otter' => dude)
        end
      end

      describe '#restorable' do
        let(:rows) { Object.new }

        before do
          stub(Sleep::Trash::Rows).new { rows }
          stub(rows).names { ['otter'] }
        end

        it('gives the trashed names with the removed ones') do
          expect(sut.restorable).to eq(['otter'])
        end
      end

      describe 'default source' do
        let(:fresh) { described_class.new.tap(&:load) }

        before do
          described_class.path = '/class/silos.json'
          mock(Roster::Saved).new('/class/silos.json') { file }
        end

        after { described_class.path = nil }

        it('reads the class path') { expect(fresh.roster.keys).to eq(names) }
      end

      describe 'custom path' do
        let(:given) { described_class.new('/given.json').tap(&:load) }

        before { mock(Roster::Saved).new('/given.json') { file } }

        it('reads the given path') { expect(given.roster.keys).to eq(names) }
      end

      describe 'roster path' do
        let(:old_roster) do
          File.expand_path('~/dude/silos/silo/.claude/skills/silo/silos.json')
        end
        let(:new_roster) { '/fixture/.claude/dude/roster.json' }
        let(:chosen) { described_class.path }

        before do
          described_class.path = nil
          stub(Env).claude { '/fixture/.claude' }
        end

        context 'when there is no roster file' do
          before do
            stub(Files).exist?(old_roster) { false }
            stub(Files).exist?(new_roster) { false }
          end

          it('is the state folder, no file') do
            expect(chosen).to eq(new_roster)
          end
        end

        context 'when only the old file is there' do
          before do
            stub(Files).exist?(old_roster) { true }
            stub(Files).exist?(new_roster) { false }
          end

          it('is the old file') { expect(chosen).to eq(old_roster) }
        end

        context 'when both files are there' do
          before do
            stub(Files).exist?(old_roster) { true }
            stub(Files).exist?(new_roster) { true }
          end

          it('is the state folder, both files') do
            expect(chosen).to eq(new_roster)
          end
        end
      end

      describe 'removed rows' do
        let(:data) do
          {
            'silos' => {
              'otter' => {
                'id' => 'uuid-o', 'dom' => 'plum', 'removed' => true,
                'emoji' => '🦦'
              },
              'heron' => { 'id' => 'uuid-h', 'dom' => 'plum' }
            },
            'doms' => {
              'plum' => { 'label' => 'P' },
              'gull' => { 'label' => 'G', 'removed' => true }
            }
          }
        end

        let(:otter) { data['silos']['otter'] }
        let(:shown) { reg.roster.keys }

        let(:marked) { { 'otter' => otter } }

        it('drops the marked dude') { expect(reg.roster.keys).to eq(['heron']) }
        it('gives the removed rows') { expect(reg.removed_rows).to eq(marked) }
        it('gives the dom') { expect(reg.parentage.dom('heron')).to eq('plum') }
        it('gives no id for removed') { expect(reg.dude_id('otter')).to be_nil }
        it('gives no emoji for removed') do
          expect(reg.emoji('otter')).to be_nil
        end
        it('leaves the marked dom out') do
          expect(reg.doms.keys).to eq(['plum'])
        end
        it('gives the marked names') { expect(reg.removed).to eq(['otter']) }
        it('knows the row') { expect(reg.known_rows['otter']).to eq(otter) }
        it('knows every row') do
          expect(reg.known_rows.keys).to eq(%w[heron otter])
        end
        it('hides the marked dude') { expect(shown).to eq(%w[heron]) }

        context 'with a removed row made by hand' do
          let(:data) do
            { 'silos' => { 'wren' => { 'id' => 'uuid-w', 'removed' => true } } }
          end

          it('hides it from the plain roster') { expect(shown).to eq([]) }
        end

        context 'when the marked row is a fork' do
          let(:data) do
            {
              'silos' => {
                'heron' => { 'id' => 'uuid-h', 'dom' => 'plum' },
                'heron ⑂ kit' => {
                  'dom' => 'plum', 'parent' => 'heron', 'fork' => 'kit',
                  'removed' => true
                }
              },
              'doms' => { 'plum' => { 'label' => 'P' } }
            }
          end
          let(:pair) { ['heron', 'heron ⑂ kit'] }

          it('hides the marked fork') { expect(shown).to eq(['heron']) }
          it('keeps the fork in rows') { expect(reg.known).to eq(pair) }
        end

        context 'when a live fork has a removed parent' do
          let(:data) do
            {
              'silos' => {
                'otter' => {
                  'id' => 'uuid-o',
                  'dom' => 'plum',
                  'removed' => true
                },
                'otter ⑂ kit' => { 'parent' => 'otter', 'fork' => 'kit' }
              },
              'doms' => { 'plum' => { 'label' => 'P' } }
            }
          end

          let(:dom) { reg.parentage.dom('otter ⑂ kit') }

          it('takes the parent dom') { expect(dom).to eq('plum') }
        end

        context 'when a fork has no dom of its own' do
          let(:data) do
            {
              'silos' => {
                'heron' => { 'id' => 'uuid-h', 'dom' => 'gull' },
                'heron ⑂ kit' => { 'parent' => 'heron' },
                'fern' => { 'id' => 'uuid-f', 'dom' => 'plum' }
              },
              'doms' => { 'gull' => { 'label' => 'G', 'removed' => true } }
            }
          end
          let(:pair) { ['heron', 'heron ⑂ kit'] }

          it('takes the fork out') { expect(reg.roster.keys).to eq(['fern']) }
          it('gives the fork as removed') { expect(reg.removed).to eq(pair) }
        end

        context 'when the marked dude is in a removed dom' do
          let(:data) do
            {
              'silos' => {
                'otter' => {
                  'id' => 'uuid-o',
                  'dom' => 'gull',
                  'removed' => true
                }
              },
              'doms' => { 'gull' => { 'label' => 'G', 'removed' => true } }
            }
          end

          it('keeps the dude in rows') { expect(reg.known).to eq(%w[otter]) }
          it('hides the dude') { expect(reg.roster.keys).to eq([]) }
        end

        context 'when the dom of a dude is removed' do
          let(:data) do
            {
              'silos' => {
                'fern' => { 'id' => 'uuid-f', 'dom' => 'gull' },
                'otter' => {
                  'id' => 'uuid-o',
                  'dom' => 'plum',
                  'removed' => true
                },
                'heron' => { 'id' => 'uuid-h', 'dom' => 'plum' }
              },
              'doms' => {
                'plum' => { 'label' => 'P' },
                'gull' => { 'label' => 'G', 'removed' => true }
              }
            }
          end
          let(:dropped) { %w[fern otter] }
          let(:plain) { %w[heron] }

          it('takes the dude out') { expect(reg.roster.keys).to eq(plain) }
          it('gives the dude as removed') { expect(reg.removed).to eq(dropped) }
        end

        context 'when the dom of a dude has no row' do
          let(:data) do
            {
              'silos' => {
                'kite' => { 'id' => 'uuid-k', 'dom' => 'moss' },
                'wren' => { 'id' => 'uuid-w' }
              },
              'doms' => { 'plum' => { 'label' => 'P' } }
            }
          end

          it('keeps the dude') { expect(reg.roster.keys).to eq(%w[kite wren]) }
          it('gives no removed names') { expect(reg.removed).to eq([]) }
        end

        context 'with no silos key' do
          let(:data) { { 'doms' => {} } }

          it('has an empty roster') { expect(reg.roster).to eq({}) }
        end
      end

      describe '#retired' do
        let(:data) do
          {
            'silos' => {
              'otter' => {
                'id' => 'uuid-o',
                'dom' => 'plum',
                'removed' => true
              },
              'heron' => { 'id' => 'uuid-h', 'dom' => 'plum' }
            },
            'doms' => { 'plum' => { 'label' => 'P' } }
          }
        end

        it('has the removed dudes') do
          expect(retired.roster.keys).to eq(%w[otter])
        end
        it('lists the live names') { expect(retired.removed).to eq(%w[heron]) }
        it('keeps the doms') { expect(retired.doms.keys).to eq(%w[plum]) }

        context 'when a dom is marked' do
          let(:data) do
            { 'silos' => {}, 'doms' => { 'gull' => { 'removed' => true } } }
          end

          it('keeps the marked dom') do
            expect(retired.doms.keys).to eq(%w[gull])
          end
        end

        context 'when the dom of a dude is removed' do
          let(:data) do
            {
              'silos' => {
                'fern' => { 'id' => 'uuid-f', 'dom' => 'gull' },
                'otter' => {
                  'id' => 'uuid-o',
                  'dom' => 'plum',
                  'removed' => true
                }
              },
              'doms' => { 'gull' => { 'label' => 'G', 'removed' => true } }
            }
          end

          it('leaves the dude out') do
            expect(retired.roster.keys).to eq(%w[otter])
          end
        end
      end

      describe '#known' do
        let(:data) do
          {
            'silos' => {
              'otter' => {
                'id' => 'uuid-o',
                'dom' => 'plum',
                'removed' => true
              },
              'heron' => { 'id' => 'uuid-h', 'dom' => 'plum' }
            },
            'doms' => {}
          }
        end

        it('has all names') { expect(reg.known).to eq(%w[heron otter]) }
        it('has them in retired') do
          expect(retired.known).to eq(%w[otter heron])
        end
      end
    end
  end
end
