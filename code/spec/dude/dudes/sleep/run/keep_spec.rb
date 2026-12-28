require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/sleep/run/keep'

module Dude
  module Dudes
    module Sleep
      module Run
        describe Keep do
          let(:sut) { described_class.new("#{dir}/state.json", state) }
          let(:dir) { '/fixture/.claude/jobs/1a2b3c4d' }
          let(:state) { Object.new }
          let(:job) do
            {
              'color' => 'green', 'cwd' => '/made/label',
              'originCwd' => '/made/origin'
            }
          end
          let(:row) do
            {
              'color' => 'green', 'label' => '/made/label',
              'originCwd' => '/made/origin', 'order' => '6'
            }
          end

          describe '#snapshot' do
            let(:there) { true }
            let(:order) { '6' }

            before do
              stub(Files).exist?("#{dir}/order") { there }
              stub(Files).read("#{dir}/order") { order }
            end

            it 'keeps the color, the cwd as label, the origin and the order' do
              expect(sut.snapshot(job)).to eq(row)
            end

            context 'when the order ends in a newline' do
              let(:order) { "6\n" }

              it 'keeps the newline of the order' do
                expect(sut.snapshot({})).to eq('order' => "6\n")
              end
            end

            context 'when the job has only a cwd and no order' do
              let(:job) { { 'cwd' => '/made/label' } }
              let(:there) { false }

              it 'keeps only the label' do
                expect(sut.snapshot(job)).to eq('label' => '/made/label')
              end
            end
          end

          describe '#restore' do
            context 'with all it kept' do
              before do
                mock(state).merge(job).ordered
                mock(Files).write("#{dir}/order", '6').ordered
              end

              it('merges the job, then writes the order') { sut.restore(row) }
            end

            context 'with an old row' do
              let(:row) { { 'id' => '1a2b3c4d', 'cwd' => '/fixture' } }

              before { mock(state).merge({}) }

              it('merges nothing and writes no order') { sut.restore(row) }
            end

            context 'with only a label' do
              let(:row) { { 'label' => '/made/label' } }

              before { mock(state).merge({ 'cwd' => '/made/label' }) }

              it('merges only the label and writes no order') do
                sut.restore(row)
              end
            end
          end
        end
      end
    end
  end
end
