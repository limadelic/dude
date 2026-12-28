require_relative '../../spec_helper'
require 'dude/uninstall/mover'

module Dude
  class Uninstall
    describe Mover do
      let(:result) { described_class.move('/a', '/to/b') }

      before { mock(files).mkdir_p('/to') }

      context 'when the move works' do
        before { mock(files).mv('/a', '/to/b') }

        it('moves the file') { expect(result).to be true }
      end

      context 'when the move fails' do
        before { stub(files).mv('/a', '/to/b') { raise files.gone } }

        it('says no') { expect(result).to be false }
      end
    end
  end
end
