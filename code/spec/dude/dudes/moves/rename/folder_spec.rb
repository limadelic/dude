require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/moves/rename/folder'

module Dude
  module Dudes
    module Moves
      describe Rename::Folder do
        let(:sut) { described_class.new(home, names, shared) }
        let(:home) { '/h/otter' }
        let(:names) { { 'otter' => 'wren' } }
        let(:shared) { true }
        let(:move) { Object.new }
        let(:homes) { { '/h/otter' => '/h/wren' } }
        let(:agents) { { 'otter' => 'wren' } }
        let(:taken) { false }

        shared_examples 'a folder with nothing to do' do
          it('has no homes') { expect(sut.homes).to eq({}) }
          it('has no agents') { expect(sut.agents).to eq({}) }
          it('is not blocked') { expect(sut.blocked?).to be false }
          it('calls nothing') { sut.call }
        end

        context 'with no home' do
          let(:home) { nil }

          before { dont_allow(Relocate::Rename).new }

          it_behaves_like 'a folder with nothing to do'
        end

        context 'with a home not on disk' do
          before { stub(Files).exist?('/h/otter') { false } }

          it_behaves_like 'a folder with nothing to do'
        end

        context 'with a home that moved already' do
          before do
            stub(Files).exist?('/h/otter') { false }
            stub(Files).exist?('/h/wren') { true }
            stub(Relocate::Rename).new('/h/otter', names, true) { move }
            stub(move).homes { homes }
            stub(move).agents { agents }
            dont_allow(move).call
          end

          it('has the homes of the move') { expect(sut.homes).to eq(homes) }
          it('is not blocked') { expect(sut.blocked?).to be false }
          it('calls nothing') { sut.call }
        end

        context 'with a home on disk' do
          before { stub(Files).exist?('/h/otter') { true } }

          context 'that calls Relocate::Rename' do
            before do
              mock(Relocate::Rename).new('/h/otter', names, true) { move }
              mock(move).call
            end

            it('calls Relocate::Rename with the home, names and shared') do
              sut.call
            end
          end

          context 'with a move' do
            before do
              stub(Relocate::Rename).new('/h/otter', names, true) { move }
              stub(move).homes { homes }
              stub(move).agents { agents }
            end

            context 'that moves' do
              before { stub(Files).exist?('/h/wren') { taken } }

              it('has the homes of Relocate::Rename') do
                expect(sut.homes).to eq(homes)
              end
              it('has the agents of the move') do
                expect(sut.agents).to eq(agents)
              end

              it('is not blocked when the target is free') do
                expect(sut.blocked?).to be false
              end

              context 'with the target on disk' do
                let(:taken) { true }

                it('is blocked') { expect(sut.blocked?).to be true }
              end
            end

            context 'that does not move' do
              let(:homes) { {} }
              let(:agents) { {} }

              it('is not blocked') { expect(sut.blocked?).to be false }
            end
          end
        end
      end
    end
  end
end
