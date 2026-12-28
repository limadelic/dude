require_relative '../../spec_helper'
require 'dude/uninstall/backup'

module Dude
  class Uninstall
    describe Backup do
      let(:sut) { described_class.new }

      describe '#copy' do
        before { mock(files).cp('/a', '/b') }

        it('copies the file') { sut.copy('/a', '/b') }
      end

      describe 'by default' do
        before { mock(files).cp('/a', '/b') }

        it('copies with FileUtils') { sut.copy('/a', '/b') }
      end
    end
  end
end
