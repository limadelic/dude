require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/birth/forks/look'

module Dude
  module Dudes
    module Birth
      module Forks
        describe Look do
          let(:dude) { Object.new }
          let(:dom) { 'fig' }
          let(:job) { { color: 'blue' } }
          let(:paint) { Object.new }
          let(:sorter) { Object.new }
          let(:sut) { described_class.new(dude) }

          before do
            stub(dude).id { 'o1' }
            stub(dude).dom { dom }
            stub(Paint).job_of('o1') { job }
          end

          describe '#call' do
            context 'when the parent has a color and a dom' do
              before do
                mock(Paint).new('k9', 'blue') { paint }
                mock(paint).call.ordered
                mock(Dom::Jobs::Sort).new('fig') { sorter }
                mock(sorter).call.ordered
              end

              it('paints, then sorts') { sut.call('k9') }
            end

            context 'when the parent has no color' do
              let(:job) { {} }

              before do
                dont_allow(Paint).new
                mock(Dom::Jobs::Sort).new('fig') { sorter }
                mock(sorter).call
              end

              it { sut.call('k9') }
            end

            context 'when the parent has no job' do
              let(:job) { nil }

              before do
                dont_allow(Paint).new
                mock(Dom::Jobs::Sort).new('fig') { sorter }
                mock(sorter).call
              end

              it { sut.call('k9') }
            end

            context 'when the parent has no dom' do
              let(:dom) { nil }

              before do
                mock(Paint).new('k9', 'blue') { paint }
                mock(paint).call
                dont_allow(Dom::Jobs::Sort).new
              end

              it { sut.call('k9') }
            end
          end
        end
      end
    end
  end
end
