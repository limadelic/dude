require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/caller_local'

module Dude
  module Local
    describe CallerLocal do
      let(:sut) { described_class.new(registry) }
      let(:registry) { Object.new }
      let(:parentage) { Object.new }
      let(:session) { Object.new }
      let(:roster) { { 'wren' => { 'type' => 'solo' } } }
      let(:local) { '/home/fig/.claude/silos/wren/CLAUDE.local.md' }

      before do
        stub(registry).roster { roster }
        stub(registry).parentage { parentage }
        stub(Claude::Session).current { session }
        stub(session).name { 'wren' }
      end

      describe '#name' do
        it('is the name of the session') { expect(sut.name).to eq 'wren' }

        context 'when asked twice' do
          let(:names) { %w[wren tern] }

          before { stub(session).name { names.shift } }

          it('gives the same name each time') do
            expect(sut.name).to eq sut.name
          end
        end
      end

      describe '#dom' do
        before { stub(parentage).dom('wren') { 'fig' } }

        it('is the dom of the caller') { expect(sut.dom).to eq 'fig' }

        context 'when the caller is a fork' do
          before do
            stub(session).name { 'wren ⑂ tern' }
            stub(parentage).dom('wren ⑂ tern') { 'plum' }
          end

          it('is the dom of the fork') { expect(sut.dom).to eq 'plum' }
        end

        context 'when the parentage has no dom for the caller' do
          before { stub(parentage).dom('wren') { nil } }

          it('is nil') { expect(sut.dom).to be_nil }
        end

        context 'when the caller has no row' do
          let(:roster) { {} }
          before { stub(parentage).dom('wren') { nil } }

          it('is nil') { expect(sut.dom).to be_nil }
        end
      end

      describe '#path' do
        context 'when the caller has a row' do
          before do
            stub(Resolver).path_of('wren') { local }
          end

          it('is the local path of the resolver') do
            expect(sut.path).to eq local
          end
        end

        context 'when the caller has no row' do
          let(:roster) { {} }
          let(:plum) { '/fixture/plum/CLAUDE.local.md' }

          before do
            dont_allow(Resolver).path_of
            stub(Env).here { '/fixture/plum/figs' }
            stub(Files).file?(anything) { |file| file == plum }
          end

          it('is the nearest local up the folders') do
            expect(sut.path).to eq plum
          end
        end

        context 'when there is no name' do
          before do
            stub(session).name { nil }
            stub(Env).here { '/fixture/plum/figs' }
            stub(Files).file?(anything) { |file| file == plum }
          end

          let(:plum) { '/fixture/plum/CLAUDE.local.md' }

          it('is the nearest local up the folders') do
            expect(sut.path).to eq plum
          end
        end

        context 'when there is no name and no local above' do
          before do
            stub(session).name { nil }
            stub(Env).here { '/fixture/plum' }
            stub(Files).file?(anything) { false }
          end

          it('is nil') { expect(sut.path).to be_nil }
        end
      end
    end
  end
end
