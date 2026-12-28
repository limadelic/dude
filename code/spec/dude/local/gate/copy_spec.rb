require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/gate/copy'

module Dude
  module Local
    module Gate
      describe Copy do
        let(:sut) { described_class.new(args) }

        describe '#targets' do
          context 'when no target directory is given' do
            let(:args) { ['/tmp/notes.md', '/fixture/out.md'] }

            it 'takes the last operand' do
              expect(sut.targets).to eq(['/fixture/out.md'])
            end
          end

          {
            '-t' => ['-t', '/fixture/kent', '/tmp/CLAUDE.local.md'],
            '--target-directory' => [
              '--target-directory', '/fixture/kent', '/tmp/CLAUDE.local.md'
            ],
            'an equals sign' => [
              '--target-directory=/fixture/kent', '/tmp/CLAUDE.local.md'
            ]
          }.each do |form, given|
            context "when the target directory is given with #{form}" do
              let(:args) { given }

              it 'takes the source name in the directory' do
                expect(sut.targets).to eq(['/fixture/kent/CLAUDE.local.md'])
              end
            end
          end

          context 'when several sources go into the directory' do
            let(:args) { ['-t', '/fixture/kent', '/tmp/a.md', '/tmp/b.md'] }
            let(:expected) { ['/fixture/kent/a.md', '/fixture/kent/b.md'] }

            it 'takes each source name in the directory' do
              expect(sut.targets).to eq(expected)
            end
          end
        end
      end
    end
  end
end
