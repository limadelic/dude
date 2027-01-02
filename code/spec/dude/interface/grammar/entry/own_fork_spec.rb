require_relative '../../../../spec_helper'
require 'dude/interface/grammar/entry/own_fork'

module Dude
  module Interface
    module Grammar
      module Entry
        describe OwnFork do
          let(:registry) { Object.new }
          let(:caller_local) { Object.new }
          let(:sut) { described_class.new(%w[todo], 'feat', registry) }

          before { stub(OwnFork::CallerLocal).new { caller_local } }

          describe '#words' do
            context 'when the caller is a dude row' do
              before do
                stub(caller_local).row? { true }
                stub(caller_local).name { 'walter' }
              end

              it { expect(sut.words).to eq %w[@ walter todo] }
            end

            context 'when the caller is no dude row' do
              before { stub(caller_local).row? { false } }

              it('refuses') { expect { sut.words }.to raise_error(/feat/) }
            end
          end
        end
      end
    end
  end
end
