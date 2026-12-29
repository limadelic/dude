require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/whole_shell'

module Dude
  module Helpers
    describe WholeShell, '.print_table' do
      let(:shell) { Object.new }
      let(:sut) { described_class.new(shell) }
      let(:list) { [['dude ls', 'List your dudes']] }

      before { mock(shell).print_table(list, indent: 2, truncate: false) }

      it('prints rows with no cut') { sut.print_table(list, indent: 2) }
    end
  end
end
