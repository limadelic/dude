require_relative '../../spec_helper'
require_relative '../../../lib/dude/grammar/leading_name'

describe Dude::Grammar::LeadingName do
  let(:pool) { ['otter', 'reed', 'heron ⑂ pear', 'lime.birch'] }
  let(:names) { -> { pool } }

  {
    %w[otter reed off] => %w[@ otter @ reed off],
    %w[otter eli] => %w[@ otter eli],
    %w[heron ⑂ pear eli] => ['@', 'heron', '⑂', 'pear', 'eli'],
    %w[heron pear eli] => ['@', 'heron', '⑂', 'pear', 'eli'],
    %w[dom fig otter off] => %w[dom fig @ otter off],
    %w[silo otter eli] => %w[silo otter eli],
    %w[kiwi on] => %w[kiwi on],
    %w[ls bogus] => %w[ls bogus],
    %w[otter ⑂ kiwi] => ['@', 'otter', '⑂', 'kiwi']
  }.each do |args, expected|
    context "when the args are #{args.join(' ')}" do
      it 'puts the @ before each name' do
        expect(described_class.new(args, [], names).call).to eq(expected)
      end
    end
  end

  context 'when the args after the stop have spaces and a newline' do
    let(:args) { ['otter', 'message', "ibis is  slow\nsecond line"] }

    it 'keeps them as they came' do
      expect(described_class.new(args, [], names).call)
        .to eq(['@', 'otter', 'message', "ibis is  slow\nsecond line"])
    end
  end

  context 'when the args have no name' do
    let(:names) { -> { raise 'no pool needed' } }

    it 'returns the args as they came' do
      args = %w[ls]
      expect(described_class.new(args, [], names).call).to equal(args)
    end
  end
end
