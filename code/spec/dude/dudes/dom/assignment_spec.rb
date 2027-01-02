require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/dom/assignment'

module Dude
  module Dudes
    module Dom
      describe Assignment do
        let(:sut) { described_class.new(doms) }
        let(:alpha) { { 'name' => 'alpha', 'path' => '/home/user/dom/alpha' } }
        let(:beta) { { 'name' => 'beta', 'path' => '/home/user/dom/beta' } }
        let(:doms) { [alpha, beta] }

        before { stub(Files).realpath { |path| path } }

        describe '#dom_of' do
          def row(name, cwd = '/home/user/elsewhere')
            { 'name' => name, 'cwd' => cwd }
          end

          def dom_at(path) = sut.dom_of(row(nil, path))

          context 'when the row names a dom and its cwd is in another' do
            let(:named) { row('beta', alpha['path']) }

            it('takes the named dom') { expect(sut.dom_of(named)).to eq 'beta' }
          end

          it 'takes the dom of a fork by its base name' do
            expect(sut.dom_of(row('beta.kent ⑂ feature'))).to eq('beta')
          end

          context 'when a dom path holds the path of another dom' do
            let(:root) { { 'name' => 'root', 'path' => '/home/user/dom' } }
            let(:doms) { [root, alpha] }
            let(:cwd) { '/home/user/dom/alpha/src' }

            it 'takes the dom of the longest path that holds the cwd' do
              expect(sut.dom_of(row('x', cwd))).to eq('alpha')
            end
          end

          context 'when two doms share a path' do
            let(:doms) do
              [
                { 'name' => 'first', 'path' => '/home/user/dom/shared' },
                { 'name' => 'second', 'path' => '/home/user/dom/shared' }
              ]
            end

            let(:cwd) { '/home/user/dom/shared/src' }

            it 'takes the first dom in order' do
              expect(sut.dom_of(row('x', cwd))).to eq('first')
            end
          end

          context 'when a dom has no path' do
            let(:pine) { { 'name' => 'pine' } }
            let(:doms) { [pine, alpha] }
            let(:cwd) { '/home/user/dom/alpha/src' }

            it 'skips it and takes the dom that holds the cwd' do
              expect(sut.dom_of(row('x', cwd))).to eq('alpha')
            end
          end

          context 'when every dom has no path' do
            let(:doms) { [{ 'name' => 'pine' }] }

            it 'takes no dom for a cwd' do
              expect(sut.dom_of(row('x', '/home/user/elsewhere'))).to be_nil
            end
          end

          it 'takes no dom when neither name nor cwd matches a path boundary' do
            expect(sut.dom_of(row('gamma', '/home/user/dom/alphax'))).to be_nil
          end

          it 'takes no dom when the name only starts with a dom name' do
            expect(sut.dom_of(row('alphax'))).to be_nil
          end

          it 'takes the dom of a fork whose base is a dom after the split' do
            expect(sut.dom_of(row('alpha ⑂ beta.x'))).to eq('alpha')
          end

          it 'takes the dom whose path is the cwd itself' do
            expect(sut.dom_of(row('x', '/home/user/dom/alpha'))).to eq('alpha')
          end

          it('no cwd takes no dom') do
            expect(sut.dom_of(row('x', nil))).to be_nil
          end

          context 'when a dom label leads to another folder than its path' do
            let(:home) do
              {
                'name' => 'home', 'path' => '/home/walter',
                'label' => '/home/walter/dom/home'
              }
            end

            let(:doms) { [home] }

            let(:in_label) { row(nil, '/home/walter/dude/src') }

            before do
              stub(Env).home { '/home/walter' }
              stub(Files).realpath('/home/walter/dom/home') do
                '/home/walter/dude'
              end
            end

            let(:elsewhere) { '/home/user/elsewhere' }

            context 'and the cwd is in the folder the label leads to' do
              it('takes the dom') { expect(sut.dom_of(in_label)).to eq('home') }
            end

            context 'and the cwd is in neither folder' do
              it('takes no dom') { expect(dom_at(elsewhere)).to be_nil }
            end
          end

          context 'when the cwd is outside a dom with no label' do
            let(:outside) { '/home/user/dude' }

            it('takes no dom') { expect(dom_at(outside)).to be_nil }
          end

          context 'when the row has no name' do
            let(:nameless) { row(nil, alpha['path']) }

            it 'takes the dom by cwd with no name' do
              expect(sut.dom_of(nameless)).to eq('alpha')
            end
          end

          context 'when a dom is on the home folder' do
            let(:doms) { [{ 'name' => 'home', 'path' => '/home/walter' }] }
            let(:at_home) { row(nil, '/home/walter') }
            let(:under_home) { row(nil, '/home/walter/src') }

            before { stub(Env).home { '/home/walter' } }

            it('takes it at home') { expect(sut.dom_of(at_home)).to eq('home') }
            it('no dom under home') { expect(sut.dom_of(under_home)).to be_nil }
          end

          context 'when the cwd is a symlink' do
            before do
              stub(Files).realpath('/home/user/link/src') do
                '/home/user/dom/alpha/src'
              end
            end

            it 'resolves it to its real path under the dom' do
              expect(sut.dom_of(row('x', '/home/user/link/src'))).to eq('alpha')
            end
          end

          context 'when a dom path is a symlink' do
            before do
              stub(Files).realpath('/home/user/dom/alpha') { '/mnt/real/alpha' }
            end

            it 'resolves it to its real path' do
              expect(sut.dom_of(row('x', '/mnt/real/alpha/src'))).to eq('alpha')
            end
          end

          context 'when a path cannot be resolved' do
            before { stub(Files).realpath { raise Files::Gone } }

            let(:cwd) { '/home/user/dom/beta/src' }

            it 'keeps the path and still matches its dom' do
              expect(sut.dom_of(row('x', cwd))).to eq('beta')
            end
          end

          context 'when a path fails to resolve with a system error' do
            before do
              stub(Files).realpath do
                raise SystemCallError.new('Not a directory', 20)
              end
            end

            let(:cwd) { '/home/user/dom/beta/src' }

            it 'keeps the path and still matches its dom' do
              expect(sut.dom_of(row('x', cwd))).to eq('beta')
            end
          end
        end
      end
    end
  end
end
