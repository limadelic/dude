require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/interface/grammar/names/dude_set'

module Dude
  module Interface
    module Grammar
      module Names
        describe DudeSet do
          let(:sut) { described_class.new(registry) }
          let(:registry) { Object.new }
          let(:roster) { { 'otter' => { 'dom' => 'plum' } } }

          before { stub(registry).roster { roster } }

          subject { sut.list?(group) }

          context 'when the list has a dude' do
            let(:group) { %w[ls dom plum] }

            it { is_expected.to be true }
          end

          context 'when the list has no dude' do
            let(:group) { %w[ls dom ann] }

            it { is_expected.to be false }
          end

          context 'when the command is no list' do
            let(:group) { %w[ls plum otter] }

            it { is_expected.to be false }
          end
        end
      end
    end
  end
end
