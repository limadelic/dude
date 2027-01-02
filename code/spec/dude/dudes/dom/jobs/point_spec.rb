require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/dom/jobs/point'

module Dude
  module Dudes
    describe Dom::Jobs::Point do
      let(:sut) { described_class.new('reef', path, registry, folder, roster) }
      let(:path) { '/home/walter/new' }
      let(:old) { '/home/walter/old' }
      let(:registry) { Object.new }
      let(:store) { Object.new }
      let(:folder) { Object.new }
      let(:roster) { Object.new }
      let(:relabel) { Object.new }
      let(:row) { { 'name' => 'reef', 'path' => old } }

      before do
        stub(Dom::Jobs::Relabel).new('reef', folder, store) { relabel }
        stub(relabel).call
        stub(Dom::Store).new(registry) { store }
        stub(store).open!('reef')
        stub(store).load { [row] }
        stub(Env).home { '/home/walter' }
        stub(Terminal).puts
      end

      describe '.form' do
        def form(words) = described_class.form(words)

        it('is the name and the path as typed') do
          expect(form(%w[dom reef mv /fig])).to eq(['reef', '/fig'])
        end

        it('is the name and a bare home as typed') do
          expect(form(%w[dom dude mv ~])).to eq(['dude', '~'])
        end

        it('is nil for a path of more words') do
          expect(form(%w[dom reef mv My Dir])).to be_nil
        end

        it('is dude with no name') do
          expect(form(%w[dom mv /home/x])).to eq(['dude', '/home/x'])
        end

        it('is nil for a dom to a dom') do
          expect(form(%w[dom reef mv dom fig])).to be_nil
        end

        it('is nil with no path') { expect(form(%w[dom reef mv])).to be_nil }

        it('is nil for a new name with no slash') do
          expect(form(%w[dom plum mv wren])).to be_nil
        end
      end

      describe '#call' do
        let(:at_home) { false }

        before do
          stub(Files).real(path) { path }
          stub(Files).directory?(path) { true }
          stub(folder).point
          stub(folder).pointing?('reef', path) { false }
          stub(folder).target('reef') { old }
          stub(roster).rows { {} }
          stub(roster).point
          stub(Dom::Jobs::Place).home?(path) { at_home }
        end

        describe 'already there' do
          let(:row) { { 'name' => 'reef', 'path' => path } }
          let(:message) { 'dom reef is in ~/new already' }

          before do
            stub(folder).pointing?('reef', path) { true }
            dont_allow(folder).point
            dont_allow(roster).point
          end

          it('refuses') { expect { sut.call }.to raise_error(Refusal, message) }
        end

        describe 'to the home' do
          let(:at_home) { true }
          let(:path) { '/home/walter' }
          let(:message) do
            'dom reef can not move to ~, its dudes would not start there'
          end

          describe 'with no label' do
            before do
              dont_allow(folder).point
              dont_allow(roster).point
            end

            it('refuses') do
              expect { sut.call }.to raise_error(Refusal, message)
            end
          end

          describe 'with the name link as its label' do
            let(:row) do
              { 'name' => 'reef', 'path' => old, 'label' => '~/dom/reef' }
            end

            before do
              dont_allow(folder).point
              dont_allow(roster).point
            end

            it('refuses') do
              expect { sut.call }.to raise_error(Refusal, message)
            end
          end

          describe 'with a label of its own' do
            let(:row) do
              { 'name' => 'reef', 'path' => old, 'label' => '~/dom/reef  🎳' }
            end

            before do
              mock(relabel).call(old, path)
              mock(folder).point('reef', path)
              mock(roster).point('doms', 'reef', path, {})
              mock(Terminal).puts('moved reef: ~/old → ~')
            end

            it('moves with the label') { sut.call }
          end
        end

        describe 'only the roster is there' do
          let(:row) { { 'name' => 'reef', 'path' => path } }

          before do
            mock(folder).point('reef', path).ordered
            mock(roster).point('doms', 'reef', path, {}).ordered
            mock(Terminal).puts('moved reef: ~/old → ~/new')
          end

          it('repairs the link and the roster') { sut.call }
        end

        describe 'with no link' do
          let(:row) { { 'name' => 'reef', 'path' => old } }

          before do
            stub(folder).target('reef') { nil }
            mock(Terminal).puts('moved reef: ~/old → ~/new')
          end

          it('takes the roster as the old folder') { sut.call }
        end

        describe 'the label' do
          before { mock(relabel).call(old, path) }

          it('is moved with the dom') { sut.call }
        end

        describe 'only the link is there' do
          before do
            stub(folder).pointing?('reef', path) { true }
            mock(folder).point('reef', path).ordered
            mock(roster).point('doms', 'reef', path, {}).ordered
          end

          it('repairs the roster') { sut.call }
        end

        describe 'a relative link' do
          before do
            stub(folder).target('reef') { 'dude' }
            stub(folder).real('reef') { '/home/walter/dude' }
            mock(Terminal).puts('moved reef: ~/dude → ~/new')
          end

          it('is the folder it leads to') { sut.call }
        end

        describe 'a link to the new folder already' do
          before do
            stub(folder).target('reef') { path }
            mock(Terminal).puts('moved reef: ~/old → ~/new')
          end

          it('takes the roster as the old folder') { sut.call }
        end

        describe 'the points' do
          before do
            mock(folder).point('reef', path).ordered
            mock(roster).point('doms', 'reef', path, {}).ordered
          end

          it('points the link, then the roster') { sut.call }
        end

        describe 'with a fork that follows' do
          before do
            mock(relabel).call(old, path) { ['reef ⑂ kit'] }
            mock(roster).point('doms', 'reef', path, {})
            mock(roster).point('doms', 'reef ⑂ kit', path, {})
          end

          it('points the fork to the new path') { sut.call }
        end

        describe 'the print' do
          before { mock(Terminal).puts('moved reef: ~/old → ~/new') }

          it('prints the move') { sut.call }
        end

        describe 'back to the old folder' do
          let(:path) { old }

          before do
            mock(folder).point('reef', old).ordered
            mock(roster).point('doms', 'reef', old, {}).ordered
          end

          it('points the link and the roster to the old path') { sut.call }
        end

        describe 'with a dude that has no home' do
          let(:home) { '/old/.claude/dudes/fig' }
          let(:rows) { { 'fig' => { 'dom' => 'reef' } } }
          let(:pointing) { Object.new }

          before do
            stub(roster).rows { rows }
            stub(Dom::Jobs::Pointing).new(rows, registry) { pointing }
            stub(pointing).homes('reef') { { 'fig' => home } }
            mock(roster).point('doms', 'reef', path, { 'fig' => home })
          end

          it('gives the dude the home it has now') { sut.call }
        end

        describe 'with no path in the roster' do
          let(:row) { { 'name' => 'reef' } }

          before do
            stub(folder).target('reef') { old }
            mock(Terminal).puts('moved reef: ~/old → ~/new')
          end

          it('takes the link as the old folder') { sut.call }
        end
      end

      describe '#call with no folder' do
        before do
          stub(Files).real(path) { nil }
          stub(folder).target('reef') { old }
          dont_allow(folder).point
          dont_allow(roster).point
        end

        it('refuses the path') do
          expect { sut.call }.to raise_error(Refusal, 'no folder at ~/new')
        end
      end
    end
  end
end
