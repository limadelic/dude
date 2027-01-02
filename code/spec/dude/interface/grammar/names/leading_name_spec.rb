require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/interface/grammar/names/leading_name'

module Dude
  module Interface
    module Grammar
      describe Names::LeadingName do
        def pool
          [
            'otter', 'reed', 'heron ⑂ pear', 'lime.birch',
            'reed ⑂ pear', 'heron ⑂ off', 'heron ⑂ wren', 'eli', 'dune.sage'
          ]
        end

        let(:names) { method(:pool) }

        def leading(args) = described_class.new(args, [], names).call

        {
          %w[otter reed off] => %w[@ otter @ reed off],
          %w[otter eli] => %w[@ otter eli],
          %w[heron ⑂ pear eli] => ['@', 'heron', '⑂', 'pear', 'eli'],
          %w[heron pear eli] => ['@', 'heron', '⑂', 'pear', 'eli'],
          %w[dom fig otter off] => %w[dom fig @ otter off],
          %w[silo otter eli] => %w[silo otter eli],
          %w[kiwi on] => %w[kiwi on],
          %w[ls bogus] => %w[ls bogus],
          %w[otter ⑂ kiwi] => ['@', 'otter', '⑂', 'kiwi'],
          %w[otter on eli] => ['@', 'otter', 'on', 'eli'],
          %w[otter timeout 5] => %w[otter timeout 5],
          ['eli', 'a b'] => ['@', 'eli', 'a b'],
          ['otter', 'off', 'reed is done'] =>
            ['@', 'otter', 'off', 'reed is done'],
          ['otter', 'on', 'reed is done'] =>
            ['@', 'otter', 'on', 'reed is done'],
          ['dom', 'fig', 'otter', 'hello all there'] =>
            ['dom', 'fig', '@', 'otter', 'hello all there'],
          ['solos', 'otter', 'hello all there'] =>
            ['solos', '@', 'otter', 'hello all there'],
          ['solos', 'wren', 'hello all there'] =>
            ['solos', '@', 'heron', '⑂', 'wren', 'hello all there'],
          ['all', 'otter', 'hello all there'] =>
            ['all', '@', 'otter', 'hello all there'],
          ['reed', 'pear', 'otter is up'] =>
            ['@', 'reed', '⑂', 'pear', 'otter is up'],
          ['solos', 'reed is done'] => ['solos', 'reed is done'],
          ['dom fig', 'reed is done'] => ['dom fig', 'reed is done'],
          ['all', 'reed is done'] => ['all', 'reed is done'],
          ['dom', 'fig', 'reed is done'] => ['dom', 'fig', 'reed is done'],
          ['reed', 'reed is done'] => ['@', 'reed', 'reed is done'],
          ['eli', 'rm the old spec'] => ['@', 'eli', 'rm the old spec'],
          ['reed', 'timeout 5'] => ['@', 'reed', 'timeout 5'],
          ['wren', 'reed is done'] =>
            ['@', 'heron', '⑂', 'wren', 'reed is done'],
          ['reed', "a\nb c"] => ['@', 'reed', "a\nb c"],
          %w[eli local] => %w[eli local],
          %w[eli migos] => %w[@ eli migos],
          %w[dom fig timeout 5] => %w[dom fig timeout 5],
          %w[dune.sage minion] => %w[@ dune.sage minion]
        }.each do |args, expected|
          context "when the args are #{args.join(' ')}" do
            it 'puts the @ before each name' do
              expect(described_class.new(args, [], names).call).to eq(expected)
            end
          end
        end

        context 'when the args after the stop have spaces and a newline' do
          let(:args) { ['otter', 'message', "ibis is  slow\nsecond line"] }
          let(:expected) do
            ['@', 'otter', 'message', "ibis is  slow\nsecond line"]
          end

          it 'keeps them as they came' do
            expect(described_class.new(args, [], names).call).to eq(expected)
          end
        end

        context 'when a verb follows a fork mark and an unknown name' do
          let(:args) { %w[otter ⑂ bogus off] }

          it 'keeps the args as they came' do
            expect(described_class.new(args, [], names).call).to equal(args)
          end
        end

        context 'when the args have no name' do
          let(:args) { %w[ls] }

          before { dont_allow(self).pool }

          it 'returns the args as they came' do
            expect(described_class.new(args, [], names).call).to equal(args)
          end
        end

        context 'when a fork is named with a verb' do
          let(:args) { %w[heron ⑂ off] }

          it('keeps the args') { expect(leading(args)).to eq(args) }
        end

        context 'when two forks end in the short name' do
          let(:args) { %w[pear eli] }

          it('refuses it') { expect { leading(args) }.to raise_error(Refusal) }
        end

        context 'when a command word is also a dude name' do
          def pool = ['rm']

          it('keeps the command') do
            expect(leading(['rm', '@walter now'])).to eq(['rm', '@walter now'])
          end
        end
      end
    end
  end
end
