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
            stub(Claude::Agents).new { agents }
            stub(agents).rows('--all') { rows }
            stub(Choice).new(registry, rows, dom, '/fig') { role }
          end

          it 'knows the live rows, the dom and the folder' do
            expect(sut.choice(dom, '/fig')).to be(role)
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
            mock(Moves::Aside).new('robin', registry) { role }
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

        describe '#idol_color' do
          let(:parked) { Object.new }

          before do
            stub(registry).roster do
              { 'spud' => { 'id' => '1f23', 'type' => 'idol' } }
            end
            stub(Paint).job_of('1f23') { job }
            stub(Kit::Parked).new { parked }
            stub(parked).read { {} }
          end

          context 'when the idol has a job with a color' do
            let(:job) { { color: 'green' } }

            it('gives the color of the job') do
              expect(sut.idol_color('mule.spud')).to eq('green')
            end
          end

          context 'when the idol is off with a color' do
            let(:job) { nil }

            before { stub(parked).read { { 'spud' => { 'color' => 'blue' } } } }

            it('gives the color of the parked row') do
              expect(sut.idol_color('mule.spud')).to eq('blue')
            end
          end

          context 'when the name is no clone' do
            let(:job) { { color: 'green' } }

            it('gives no color') { expect(sut.idol_color('robin')).to be_nil }
          end

          context 'when the name is a clone of a solo with a color' do
            let(:job) { { color: 'blue' } }

            before do
              stub(registry).roster do
                { 'robin' => { 'id' => '1f23', 'type' => 'solo' } }
              end
            end

            it('gives no color') do
              expect(sut.idol_color('elm.robin')).to be_nil
            end
          end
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
