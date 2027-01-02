require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/dom/jobs/pointing'

module Dude
  module Dudes
    describe Dom::Jobs::Pointing do
      let(:registry) { Object.new }
      let(:folders) { Object.new }
      let(:home) { '/old/.claude/dudes/fig' }
      let(:fig) { { 'id' => 'f1', 'dom' => 'reef' } }
      let(:oak) { { 'id' => 'o1', 'dom' => 'reef', 'home' => '/h' } }
      let(:rows) { { 'fig' => fig, 'oak' => oak } }
      let(:sut) { described_class.new(rows, registry) }

      describe '#homes' do
        describe 'a homeless dude with a folder' do
          before do
            stub(Roster::Folders).new('fig', fig, registry) { folders }
            stub(folders).all { [home] }
            stub(Files).directory?(home) { true }
          end

          it('gives him the home he has now') do
            expect(sut.homes('reef')).to eq('fig' => home)
          end
        end

        describe 'a homeless dude with no folder' do
          before do
            stub(Roster::Folders).new('fig', fig, registry) { folders }
            stub(folders).all { [home] }
            stub(Files).directory?(home) { false }
          end

          it('is left out') { expect(sut.homes('reef')).to eq({}) }
        end

        describe 'a dude with a home' do
          let(:fig) { { 'id' => 'f1', 'dom' => 'reef', 'home' => home } }

          before { dont_allow(Roster::Folders).new }

          it('is left out') { expect(sut.homes('reef')).to eq({}) }
        end

        describe 'a dude of another dom' do
          let(:fig) { { 'id' => 'f1', 'dom' => 'plum' } }

          before { dont_allow(Roster::Folders).new }

          it('is left out') { expect(sut.homes('reef')).to eq({}) }
        end

        describe 'a fork' do
          let(:fig) { { 'id' => 'f1', 'dom' => 'reef', 'parent' => 'oak' } }

          before { dont_allow(Roster::Folders).new }

          it('is left out') { expect(sut.homes('reef')).to eq({}) }
        end
      end

      describe '.change' do
        let(:data) do
          {
            'doms' => { 'reef' => { 'path' => '/old' } },
            'dudes' => { 'fig' => { 'id' => 'f1' } }
          }
        end

        before do
          described_class.change(data, 'doms', 'reef', '/new', 'fig' => home)
        end

        it('sets the path of the dom') do
          expect(data['doms']['reef']['path']).to eq('/new')
        end

        it('sets the home of the dude') do
          expect(data['dudes']['fig']['home']).to eq(home)
        end
      end
    end
  end
end
