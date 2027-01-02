require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/moves/trash/rows'
require_relative '../../../../../lib/dude/dudes/moves/rename/family'

module Dude
  module Dudes
    module Moves
      describe Trash::Rows do
        let(:sut) { described_class.new('/tmp/x') }

        before do
          stub(Files).entries('/tmp/x/rm') { %w[a b c d] }
          stub(Files).json('/tmp/x/rm/d/row.json') { raise Files::Broken }
          stub(Files).json('/tmp/x/rm/a/row.json') { { 'name' => 'dude' } }
          stub(Files).json('/tmp/x/rm/b/row.json') { b_row }
          stub(Files).json('/tmp/x/rm/c/row.json') do
            { 'name' => 'otter', 'roster' => { 'dom' => 'elm' } }
          end
          stub(Files).mtime('/tmp/x/rm/a/row.json') { 1 }
          stub(Files).mtime('/tmp/x/rm/b/row.json') { 2 }
        end

        let(:b_row) do
          { 'name' => 'dude', 'roster' => { 'home' => '/h/dude' } }
        end

        describe '#row' do
          it('gives the roster row of the newest folder') do
            expect(sut.row('dude')).to eq('home' => '/h/dude')
          end

          it('gives nil when no row has the name') do
            expect(sut.row('gull')).to be_nil
          end
        end

        describe '#names' do
          it('gives the name of each row') do
            expect(sut.names).to eq %w[dude dude otter]
          end
        end

        describe '#rows' do
          let(:names) { sut.rows.map { |row| row['name'] } }

          it('gives each row') { expect(names).to eq %w[dude dude otter] }
        end

        describe '#dom_names' do
          it('gives the trashed dudes of the dom') do
            expect(sut.dom_names('elm')).to eq %w[otter]
          end

          it('gives nothing for a dom with no trashed dude') do
            expect(sut.dom_names('plum')).to eq []
          end

          context 'when a fork has the dom of its core' do
            let(:tern) { 'plum.finch ⑂ tern' }

            before do
              stub(Files).entries('/tmp/x/rm') { %w[e f] }
              stub(Files).json('/tmp/x/rm/e/row.json') do
                { 'name' => 'plum.finch', 'roster' => { 'dom' => 'plum' } }
              end
              stub(Files).json('/tmp/x/rm/f/row.json') do
                { 'name' => tern, 'roster' => {} }
              end
            end

            it('gives the fork with its core') do
              expect(sut.dom_names('plum')).to eq ['plum.finch', tern]
            end
          end
        end

        describe '#newest' do
          it('gives the newest folder of the name') do
            expect(sut.newest('dude')).to eq '/tmp/x/rm/b'
          end

          it('gives nil when no row has the name') do
            expect(sut.newest('gull')).to be_nil
          end
        end

        describe '#rename' do
          let(:lark) do
            { 'name' => 'lark ⑂ kit', 'roster' => { 'parent' => 'lark' } }
          end
          let(:gull) do
            { 'name' => 'gull ⑂ kit', 'roster' => { 'parent' => 'gull' } }
          end
          let(:kept) do
            { 'name' => 'larkx ⑂ kit', 'roster' => { 'parent' => 'larkx' } }
          end

          let(:names) { { 'lark' => 'larkx' } }
          let(:family) { Rename::Family }
          let(:homes) { {} }
          let(:agents) { {} }
          let(:run) { sut.rename(names, family, homes, agents) }

          before do
            stub(Files).entries('/tmp/x/rm') { %w[e f] }
            stub(Files).json('/tmp/x/rm/e/row.json') { lark }
            stub(Files).json('/tmp/x/rm/f/row.json') { gull }
          end

          context 'with a fork of the old name' do
            before { mock(Files).save('/tmp/x/rm/e/row.json', kept) }

            it('saves it with the new name') { run }
          end

          context 'with an off row of the fork' do
            let(:homes) { { '/h/lark' => '/h/larkx' } }
            let(:lark) do
              {
                'name' => 'lark ⑂ kit', 'roster' => { 'parent' => 'lark' },
                'off' => { 'cwd' => '/h/lark' }
              }
            end
            let(:kept) do
              {
                'name' => 'larkx ⑂ kit', 'roster' => { 'parent' => 'larkx' },
                'off' => { 'cwd' => '/h/larkx' }
              }
            end

            before { mock(Files).save('/tmp/x/rm/e/row.json', kept) }

            it('gives the off row the new home') { run }
          end

          context 'with a flag name on an off row of the fork' do
            let(:homes) { { '/h/lark' => '/h/larkx' } }
            let(:lark) do
              {
                'name' => 'lark ⑂ kit', 'roster' => { 'parent' => 'lark' },
                'off' => { 'flags' => ['--name', 'lark ⑂ kit'] }
              }
            end
            let(:kept) do
              {
                'name' => 'larkx ⑂ kit', 'roster' => { 'parent' => 'larkx' },
                'off' => { 'flags' => ['--name', 'larkx ⑂ kit'] }
              }
            end

            before { mock(Files).save('/tmp/x/rm/e/row.json', kept) }

            it('names the flag with the new name of the fork') { run }
          end

          context 'with a fork of another parent' do
            before do
              stub(Files).entries('/tmp/x/rm') { %w[f] }
              dont_allow(Files).save
            end

            it('does not save it') { run }
          end
        end
      end
    end
  end
end
