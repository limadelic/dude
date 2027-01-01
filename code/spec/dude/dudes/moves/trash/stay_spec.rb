require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/moves/trash/stay'

module Dude
  module Dudes
    module Moves
      describe Trash::Stay do
        let(:sut) { described_class.new('api', '/fig/api', '/trash/api') }
        let(:roster) { Object.new }
        let(:from) { '/trash/api/home/CLAUDE.local.kit.md' }
        let(:to) { '/fig/api/CLAUDE.local.kit.md' }

        before do
          stub(Roster).new { roster }
          stub(roster).forks('api') { [{ 'fork' => 'kit' }] }
        end

        describe '#call' do
          context 'when a live fork has its local in the trash' do
            before do
              stub(Files).exist?(from) { true }
              stub(Files).exist?(to) { false }
              mock(Files).mkdir_p('/fig/api')
              mock(Files).mv(from, to)
            end

            it('moves the local back to its path') { sut.call }
          end

          context 'when the path has a file already' do
            before do
              stub(Files).exist?(from) { true }
              stub(Files).exist?(to) { true }
              dont_allow(Files).mv
            end

            it('leaves the local where it is') { sut.call }
          end

          context 'when no fork is live' do
            before do
              stub(roster).forks('api') { [] }
              dont_allow(Files).mv
            end

            it('does nothing') { sut.call }
          end
        end
      end
    end
  end
end
