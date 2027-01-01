require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/interface/cli'

module Dude
  module Interface
    describe Cli, '.help' do
      let(:shell) { described_class.new.shell }
      let(:help) { described_class.help(shell) }

      before do
        mock(Grammar::Sentence).verbs.with_no_args { 'sing' }
        stub(shell).print_table
        stub(shell).say
        mock(shell).say('Sentence commands: sing')
      end

      it('says the sentence commands') { help }
    end
  end
end

module Dude
  module Interface
    describe Cli, '.checked' do
      let(:registry) { Object.new }
      let(:args) { %w[bar lark] }
      let(:roster) { { 'lark' => {} } }
      let(:named) { [Filters::NAMED, 'lark', 'bar'] }
      let(:sut) { described_class.checked(args, registry) }

      let(:live) { Object.new }

      before do
        stub(registry).roster { roster }
        stub(Dudes::Lists::Known).new(registry) { live }
        stub(live).answers? { false }
      end

      it('puts a dude name first after bar') { expect(sut).to eq named }

      context 'when a dude name is before ls' do
        let(:args) { %w[walter ls] }

        before do
          stub(Grammar::Names::SwitchName).rewrite { |args| args }
          stub(registry).doms { {} }
          stub(registry).removed_rows { {} }
          stub(registry).trashed_rows { {} }
        end

        it('refuses the name') { expect { sut }.to raise_error(Dudes::NoDude) }
      end

      context 'when a dude name is before a filter word' do
        let(:args) { %w[walter solo] }

        before { stub(Grammar::Names::SwitchName).rewrite { |args| args } }

        it('the command is not refused') { expect(sut).to eq %w[walter solo] }
      end

      context 'when mv has a dude name and one word' do
        let(:args) { %w[mv walter donny] }

        before do
          stub(Grammar::Names::SwitchName).rewrite { |args| args }
          stub(registry).doms { {} }
          stub(registry).removed_rows { {} }
          stub(registry).trashed_rows { {} }
        end

        it('refuses the name') { expect { sut }.to raise_error(Dudes::NoDude) }
      end

      context 'when a set is followed by a name' do
        let(:list) { Object.new }
        let(:args) { %w[loops walter] }

        before do
          stub(Filters).sources { { 'loops' => list } }
          stub(list).clear
        end

        it { expect(sut).to eq ['@', 'walter', 'loops'] }
      end

      context 'when a live dude with no row is before a command' do
        let(:found) { described_class.unnamed(%w[sage todos], registry) }

        before do
          stub(registry).doms { {} }
          stub(live).answers? { true }
        end

        it('is no nobody') { expect(found).to be_nil }
      end

      context 'when a command is before a command word' do
        let(:found) { described_class.unnamed(%w[todos rm 1], registry) }

        before { dont_allow(Dudes::Lists::Known).new }

        it('asks no live list') { expect(found).to be_nil }
      end

      context 'when a dude is named like a bar piece' do
        let(:args) { %w[bar usage] }
        let(:roster) { { 'usage' => {} } }

        it('keeps the piece usage') { expect(sut).to eq %w[bar usage] }
      end
    end

    describe Cli, '.start of a dom point' do
      let(:point) { Object.new }

      before do
        stub(Dudes::Dom::Jobs::Point).new('reef', '/fig', anything) { point }
        mock(point).call
      end

      it('points the dom to the path as typed') do
        described_class.start(%w[dom reef mv /fig])
      end
    end

    describe Cli, '.start of a dom point to home' do
      let(:point) { Object.new }

      before do
        stub(Dudes::Dom::Jobs::Point).new('dude', '~', anything) { point }
        mock(point).call
      end

      it('points the dude dom to home') do
        described_class.start(%w[dom dude mv ~])
      end
    end

    describe Cli, '.section?' do
      let(:bare) { Object.new }

      before do
        stub(Grammar::Entry::BareCommand).new { bare }
        mock(bare).global_word? { true }
      end

      it('asks the bare command for a section') do
        expect(described_class.section?(%w[git])).to be true
      end
    end
  end
end
