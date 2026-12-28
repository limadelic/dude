require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/recap/riley'

module Dude
  module Local
    module Recap
      describe Riley do
        let(:sut) { described_class.new(path) }
        let(:path) { '/proj/CLAUDE.local.md' }
        let(:riley) { '- riley: blorp' }
        let(:file) { "## Riley\n#{riley}\n## Todo\n- todo: x\n" }

        before do
          stub(Files).text(path) { file }
        end

        shared_examples 'no riley line' do
          it 'returns nil' do
            expect(sut.line).to be_nil
          end
        end

        describe '#line' do
          context 'when a local is found' do
            it 'returns the riley line' do
              expect(sut.line).to eq(riley)
            end
          end

          context 'when no local is found' do
            let(:path) { nil }

            it_behaves_like 'no riley line'
          end

          context 'when the local file is missing' do
            before do
              stub(Files).text(path) { nil }
            end

            it_behaves_like 'no riley line'
          end

          context 'when the section has other rows' do
            let(:file) { "## Riley\n- a: 1\n#{riley}\n- b: 2\n## Todo\n" }

            it 'returns only the riley line' do
              expect(sut.line).to eq(riley)
            end
          end

          context 'when the riley heading has trailing spaces' do
            let(:file) { "## Riley   \n#{riley}\n## Todo\n" }

            it 'returns the riley line' do
              expect(sut.line).to eq(riley)
            end
          end

          context 'when the local has CRLF line endings' do
            let(:file) { "## Riley\r\n#{riley}\r\n## Todo\r\n" }

            it 'returns the riley line without carriage returns' do
              expect(sut.line).to eq(riley)
            end
          end

          context 'when the riley row has trailing spaces' do
            let(:file) { "## Riley\n#{riley}   \n## Todo\n" }

            it 'returns the row without them' do
              expect(sut.line).to eq(riley)
            end
          end

          context 'when the riley line is the last row of the section' do
            let(:file) { "## Riley\n- a: 1\n#{riley}\n" }

            it 'returns the riley line' do
              expect(sut.line).to eq(riley)
            end
          end

          context 'when riley is the last section' do
            let(:file) { "## Todo\n- todo: x\n## Riley\n#{riley}\n" }

            it 'returns the riley line' do
              expect(sut.line).to eq(riley)
            end
          end

          context 'when the heading is another case' do
            let(:file) { "## riley\n#{riley}\n" }

            it_behaves_like 'no riley line'
          end

          context 'when the heading is level 1' do
            let(:file) { "# Riley\n#{riley}\n" }

            it_behaves_like 'no riley line'
          end

          context 'when the heading is level 3' do
            let(:file) { "### Riley\n#{riley}\n" }

            it_behaves_like 'no riley line'
          end

          context 'when the riley line sits under a level 3 heading' do
            let(:file) { "## Riley\n### Notes\n#{riley}\n" }

            it_behaves_like 'no riley line'
          end

          context(
            'when a level 1 heading ends the section before the riley line'
          ) do
            let(:file) { "## Riley\n- a: 1\n# Other\n#{riley}\n" }

            it_behaves_like 'no riley line'
          end

          context 'when the riley line is in another section' do
            let(:file) { "## Todo\n#{riley}\n## Riley\n- a: 1\n" }

            it_behaves_like 'no riley line'
          end

          context 'when the riley section has no riley line' do
            let(:file) { "## Riley\n- a: 1\n## Todo\n- todo: x\n" }

            it_behaves_like 'no riley line'
          end

          context 'when the riley section is absent' do
            let(:file) { "notes\n## Todo\n- todo: x\n" }

            it_behaves_like 'no riley line'
          end

          context 'when the riley section is empty' do
            let(:file) { "## Riley\n\n\n## Todo\n" }

            it_behaves_like 'no riley line'
          end

          context 'when the local has only the old riley line' do
            let(:file) { "Riley: blorp\n" }

            it_behaves_like 'no riley line'
          end
        end
      end
    end
  end
end
