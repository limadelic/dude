require_relative '../../../spec_helper'
require 'dude/interface/help/whole_shell'

module Dude
  module Interface
    module Help
      describe WholeShell, '.print_table' do
        let(:shell) { Object.new }
        let(:sut) { described_class.new(shell) }
        let(:list) { [['dude ls', 'List your dudes']] }

        before { mock(shell).print_table(list, indent: 2, truncate: false) }

        it('prints rows with no cut') { sut.print_table(list, indent: 2) }
      end

      describe WholeShell, '.say' do
        let(:shell) { Object.new }
        let(:sut) { described_class.new(shell) }

        context 'when nothing follows the blank line' do
          before { dont_allow(shell).say }

          it('drops it') { sut.say }
        end

        context 'when text follows the blank line' do
          before do
            mock(shell).say.ordered
            mock(shell).say('Options:').ordered
            sut.say
          end

          it('prints it before the text') { sut.say 'Options:' }
        end
      end
    end
  end
end
