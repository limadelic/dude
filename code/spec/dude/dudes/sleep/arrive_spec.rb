require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/sleep/arrive'

module Dude
  module Dudes
    module Sleep
      describe Arrive do
        let(:sut) { described_class.new('robin', '1a2b3c4d', registry) }
        let(:home) { '/fixture/home/robin' }
        let(:known) { { 'robin' => { 'home' => home, 'dom' => 'fig' } } }
        let(:registry) do
          Object.new.tap { |roster| stub(roster).known_rows { known } }
        end
        let(:folder) { '/fixture/dom/fig' }
        let(:mover) { Object.new }

        describe '#call' do
          context 'when the dude has a dom' do
            before do
              stub(Birth::StartFolder).of('robin', 'fig', registry) { folder }
              mock(Dom::Jobs::Move)
                .new('fig', 'robin', place: folder, job: '1a2b3c4d') { mover }
              mock(mover).call
            end

            it('moves the job to the dom folder') { sut.call }
          end

          context 'when the dom is removed and has no folder' do
            before do
              stub(Birth::StartFolder).of('robin', 'fig', registry) { nil }
              dont_allow(Dom::Jobs::Move).new
            end

            it('moves nothing') { sut.call }
          end

          context 'when the move finds no transcript' do
            let(:lost) { 'no transcript for 1a2b3c4d' }
            let(:error) { Claude::Failure::Failed }

            before do
              stub(Birth::StartFolder).of('robin', 'fig', registry) { folder }
              stub(Dom::Jobs::Move)
                .new('fig', 'robin', place: folder, job: '1a2b3c4d') { mover }
              stub(mover).call do
                raise Dom::Unknown, lost
              end
            end

            it('fails it') { expect { sut.call }.to raise_error(error, lost) }
          end

          context 'when the dude has no dom' do
            let(:known) { { 'robin' => { 'home' => home } } }

            before { dont_allow(Dom::Jobs::Move).new }

            it('moves nothing') { sut.call }
          end
        end
      end
    end
  end
end
