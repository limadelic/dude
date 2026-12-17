require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/copy'

describe Dude::Local::Copy do
  let(:sut) { described_class.new(args) }
  let(:dir) { '/fixture/kent' }
  let(:source) { '/tmp/CLAUDE.local.md' }

  describe '#targets' do
    context 'when no target directory is given' do
      let(:args) { ['/tmp/notes.md', '/fixture/out.md'] }

      it 'takes the last operand' do
        expect(sut.targets).to eq(['/fixture/out.md'])
      end
    end

    context 'when the target directory is given with -t' do
      let(:args) { ['-t', dir, source] }

      it 'takes the source name in the directory' do
        expect(sut.targets).to eq(["#{dir}/CLAUDE.local.md"])
      end
    end

    context 'when the target directory is given with --target-directory' do
      let(:args) { ['--target-directory', dir, source] }

      it 'takes the source name in the directory' do
        expect(sut.targets).to eq(["#{dir}/CLAUDE.local.md"])
      end
    end

    context 'when the target directory is given with an equals sign' do
      let(:args) { ["--target-directory=#{dir}", source] }

      it 'takes the source name in the directory' do
        expect(sut.targets).to eq(["#{dir}/CLAUDE.local.md"])
      end
    end

    context 'when several sources go into the directory' do
      let(:args) { ['-t', dir, '/tmp/a.md', '/tmp/b.md'] }

      it 'takes each source name in the directory' do
        expect(sut.targets).to eq(["#{dir}/a.md", "#{dir}/b.md"])
      end
    end
  end
end
