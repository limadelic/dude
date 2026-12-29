require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/birth/kit'

module Dude
  module Dudes
    module Birth
      describe Kit do
        let(:sut) { described_class.new(registry) }
        let(:registry) { Object.new }
        let(:role) { Object.new }

        describe '#choice' do
          let(:agents) { Object.new }
          let(:rows) { [{ 'name' => 'robin' }] }
          let(:dom) { { 'name' => 'fig' } }

          before do
            stub(Loops::Agents).new { agents }
            stub(agents).rows('--all') { rows }
            stub(Choice).new(registry, rows, dom, '/fig') { role }
          end

          it 'knows the live rows, the dom and the folder' do
            expect(sut.choice(dom, '/fig')).to be(role)
          end
        end

        describe '#home' do
          before { stub(Home).new('/fig', 'fig', 'robin') { role } }

          it 'is the home of the name in the dom' do
            expect(sut.home('/fig', 'fig', 'robin')).to be(role)
          end
        end

        describe '#jobs' do
          before { stub(Jobs).new('robin') { role } }

          it('are the jobs of the name') do
            expect(sut.jobs('robin')).to be(role)
          end
        end

        describe '#start' do
          before do
            stub(Start).new('robin', '/fig', '/home') { role }
            stub(role).call { 'r1' }
          end

          it 'starts the name in the folder with its home' do
            expect(sut.start('robin', '/fig', '/home')).to eq('r1')
          end
        end

        describe '#written?' do
          before do
            mock(TranscriptWait).new('r1') { role }
            mock(role).call { false }
          end

          it('gives the wait answer') do
            expect(sut.written?('r1')).to be(false)
          end
        end

        describe '#aside' do
          before do
            mock(Aside).new('robin', registry) { role }
            mock(role).call { 'robin2' }
          end

          it('gives the free name') do
            expect(sut.aside('robin')).to eq('robin2')
          end
        end

        describe '#paint' do
          before do
            mock(Paint).new('1f23', 'red') { role }
            mock(role).call { true }
          end

          it('gives true') { expect(sut.paint('1f23', 'red')).to be(true) }
        end

        describe '#place' do
          let(:sorter) { Object.new }

          before do
            stub(Dom::Jobs::Move).new('fig', 'robin') { role }
            stub(Dom::Jobs::Sort).new('fig') { sorter }
            mock(role).call.ordered
            mock(sorter).call.ordered
          end

          it('moves, then sorts the dom') { sut.place('fig', 'robin') }
        end

        describe '#claim' do
          before do
            mock(Roster).new { role }
            mock(role).claim('dudes', 'robin', { 'id' => 'r1' }) { true }
          end

          it('claims the name in the dudes') do
            expect(sut.claim('robin', { 'id' => 'r1' })).to be(true)
          end
        end

        describe '#drop' do
          before do
            mock(Roster).new { role }
            mock(role).drop('dudes', 'robin')
          end

          it('drops the name from the live rows') { sut.drop('robin') }
        end
      end
    end
  end
end
