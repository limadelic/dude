require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/interface/cli'

module Dude
  module Helpers
    describe Interface::Cli, '.help' do
      let(:shell) { described_class.new.shell }
      let(:help) { described_class.help(shell) }

      before do
        mock(Interface::Grammar::Sentence).verbs.with_no_args { 'sing' }
        stub(shell).print_table
        stub(shell).say
        mock(shell).say('Sentence commands: sing')
      end

      it('says the sentence commands') { help }
    end
  end
end

module Dude
  module Helpers
    describe Interface::Cli, '.checked' do
      let(:registry) { Object.new }
      let(:args) { %w[bar lark] }
      let(:roster) { { 'lark' => {} } }
      let(:named) { [Interface::Filters::NAMED, 'lark', 'bar'] }
      let(:sut) { described_class.checked(args, registry) }

      before { stub(registry).roster { roster } }

      it('puts a dude name first after bar') { expect(sut).to eq named }

      context 'when a dude is named like a bar piece' do
        let(:args) { %w[bar usage] }
        let(:roster) { { 'usage' => {} } }

        it('keeps the piece usage') { expect(sut).to eq %w[bar usage] }
      end
    end
  end
end
