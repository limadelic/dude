require_relative '../../spec_helper'
require 'dude/uninstall/backup'

describe Dude::Uninstall::Backup do
  include RR::DSL

  let(:tools) { Object.new }
  let(:sut) { described_class.new(tools: tools) }

  describe '#copy' do
    before { mock(tools).cp('/a', '/b') }

    it('copies the file with the tools') { sut.copy('/a', '/b') }
  end

  describe 'by default' do
    before { mock(FileUtils).cp('/a', '/b') }

    it('copies with FileUtils') { described_class.new.copy('/a', '/b') }
  end
end
