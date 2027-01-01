require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/dom/jobs/sort'

module Dude
  module Dudes
    module Dom
      module Jobs
        describe Sort do
          let(:sut) { described_class.new(dom) }
          let(:dom) { 'zoo' }
          let(:label) { '/home/zoo🦁' }
          let(:parent) { '/home/zoo🦁' }
          let(:registry) { Object.new }
          let(:labeler) { Object.new }
          let(:repair) { Object.new }
          let(:donname) { Object.new }
          let(:reader) { Object.new }
          let(:files) { {} }
          let(:jobs) { [] }

          before do
            stub(Files).write { |path, text| files[path] = text }
            mock(Roster::Reader).new { registry }
            mock(registry).load
            mock(Label).new(dom, registry) { labeler }
            mock(labeler).call { label }
          end

          def mock_pieces
            mock(Repair).new(dom, registry, label) { repair }
            mock(repair).call
            mock(DonName).new(dom, registry) { donname }
            mock(donname).call { 'el' }
          end

          def mock_reader
            mock(Claude::Job::Reader).new { reader }
            mock(reader).call { jobs }
          end

          def order(dir)
            files["/jobs/#{dir}/order"]
          end

          def written
            files
              .select { |path, _| path.end_with?('/order') }
              .sort_by { |_, number| number.to_i }
              .map { |path, _| File.basename(File.dirname(path)) }
          end

          describe 'sorting' do
            let(:jobs) do
              [
                { dir: '/jobs/a', cwd: label, name: 'zoo.a', createdAt: 'c1' },
                { dir: '/jobs/b', cwd: label, name: 'zoo.b', createdAt: 'c2' },
                {
                  dir: '/jobs/x', cwd: '/elsewhere', name: 'x',
                  createdAt: 'c3'
                }
              ]
            end

            before do
              mock_pieces
              mock_reader
              mock(Place).inside?(label, label) { true }.twice
              mock(Place).inside?('/elsewhere', label) { false }
              mock(Rank).of('zoo.a', 'el', created_at: 'c1') { 2 }
              mock(Rank).of('zoo.b', 'el', created_at: 'c2') { 1 }
              dont_allow(Rank).of('x', 'el', created_at: 'c3')
              sut.call
            end

            it('numbers the jobs by rank') { expect(written).to eq(%w[b a]) }

            it('skips a job outside the label') do
              expect(written).not_to include('x')
            end

            context 'with spaces in the label' do
              let(:label) { '/home/zoo  🦁' }

              it('numbers under a label with spaces') do
                expect(written).to eq(%w[b a])
              end
            end
          end

          describe 'forked dom' do
            let(:dom) { 'zoo ⑂ feat' }
            let(:label) { '/home/zoo ⑂ feat' }
            let(:files) { { '/jobs/parent/order' => '5' } }
            let(:jobs) do
              [
                {
                  dir: '/jobs/fork', cwd: label, name: 'zoo.x',
                  createdAt: 'c1'
                },
                {
                  dir: '/jobs/parent', cwd: parent,
                  name: 'zoo.a', createdAt: 'c2'
                }
              ]
            end

            before do
              mock_pieces
              mock_reader
              mock(Place).inside?(label, label) { true }
              mock(Place).inside?(parent, label) { false }
              mock(Rank).of('zoo.x', 'el', created_at: 'c1') { 1 }
              sut.call
            end

            it('numbers the fork sessions') { expect(order('fork')).to eq('1') }

            it('leaves the parent as it is') do
              expect(order('parent')).to eq('5')
            end
          end

          describe 'parent dom' do
            let(:fork_label) { '/home/zoo ⑂ feat' }
            let(:jobs) do
              [
                {
                  dir: '/jobs/fork', cwd: fork_label,
                  name: 'zoo.x', createdAt: 'c1'
                }
              ]
            end

            before do
              mock_pieces
              mock_reader
              mock(Place).inside?(fork_label, label) { false }
              sut.call
            end

            it('skips the fork') { expect(order('fork')).to be_nil }
          end

          describe 'dom with no label' do
            let(:label) { raise Unknown, 'no label for zoo' }

            before { dont_allow(Files).write }

            it('raises a dom error') do
              expect { sut.call }.to raise_error(Unknown)
            end
          end
        end
      end
    end
  end
end
