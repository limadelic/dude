require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/section/unfork'

module Dude
  module Local
    module Section
      describe Unfork do
        let(:sut) { described_class.new('wren', 'dew', '/home/pine') }
        let(:folder) { Object.new }
        let(:local) { '/plum/wren/CLAUDE.local.dew.md' }
        let(:own) { '/home/pine/CLAUDE.local.md' }

        before do
          stub(Folder).new('wren', known: true) { folder }
          stub(folder).path { '/plum/wren' }
        end

        describe '#aside' do
          context 'when the fork has a local' do
            before do
              stub(Files).exist?(local) { true }
              mock(Dudes::Moves::Bak).aside(own)
            end

            it('sets own aside') { sut.aside }
          end

          context 'when the fork has no local' do
            before do
              stub(Files).exist?(local) { false }
              dont_allow(Dudes::Moves::Bak).aside
            end

            it('sets nothing aside') { sut.aside }
          end
        end

        describe '#move' do
          context 'when the fork has a local' do
            before do
              stub(Files).exist?(local) { true }
              mock(Files).mv(local, own)
            end

            it('moves the local to own') { sut.move }
          end

          context 'when the fork has no local' do
            before do
              stub(Files).exist?(local) { false }
              dont_allow(Files).mv
            end

            it('moves nothing') { sut.move }
          end
        end

        describe 'when the parent has no folder' do
          before do
            mock(Folder).new('wren', known: true) { folder }
            stub(folder).path { nil }
            dont_allow(Dudes::Moves::Bak).aside
            dont_allow(Files).mv
          end

          it('sets nothing aside and moves nothing') { sut.aside; sut.move }
        end
      end
    end
  end
end
