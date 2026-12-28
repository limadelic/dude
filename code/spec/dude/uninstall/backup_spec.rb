require_relative '../../spec_helper'
require 'dude/uninstall/backup'

describe Dude::Uninstall::Backup do
  include RR::DSL

  let(:files) { Object.new }
  let(:sut) { described_class.new(files: files) }

  describe '#copy' do
    before { mock(files).cp('/a', '/b') }

    it('copies the file') { sut.copy('/a', '/b') }
  end

  describe 'by default' do
    before { mock(Dude::Files).cp('/a', '/b') }

    it('copies with FileUtils') { described_class.new.copy('/a', '/b') }
  end
end
