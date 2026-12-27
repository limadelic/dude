require_relative '../../spec_helper'
require 'dude/uninstall/mover'

describe Dude::Uninstall::Mover do
  include RR::DSL

  let(:result) { described_class.move('/a', '/to/b') }

  before { mock(FileUtils).mkdir_p('/to') }

  context 'when the move works' do
    before { mock(FileUtils).mv('/a', '/to/b') }

    it('moves the file') { expect(result).to be true }
  end

  context 'when the move fails' do
    before { stub(FileUtils).mv('/a', '/to/b') { raise Errno::ENOENT } }

    it('says no') { expect(result).to be false }
  end
end
