require_relative '../../spec_helper'
require_relative '../../../lib/dude/silo/parked'
require 'fileutils'

describe Dude::Silo::Parked do
  include RR::DSL

  let(:sut) { described_class.new(path) }
  let(:path) { '/fixture/.claude/dude/off.json' }
  let(:fig) { { 'id' => 'f1', 'cwd' => '/fig' } }
  let(:oak) { { 'id' => 'o1', 'cwd' => '/oak' } }
  let(:files) { {} }

  before do
    stub(File).exist?(path) { files.key?(path) }
    stub(JSON).load_file(path) { JSON.parse(files.fetch(path)) }
    stub(FileUtils).mkdir_p
    stub(File).write { |file, content| files[file] = content }
    stub(File).rename { |from, to| files[to] = files.delete(from) }
  end

  describe '#read' do
    it 'reads a missing file as empty' do
      expect(sut.read).to eq({})
    end

    it 'reads the rows in the file' do
      files[path] = JSON.generate('fig' => fig)

      expect(sut.read).to eq('fig' => fig)
    end
  end

  describe '#save' do
    before { files[path] = JSON.generate('oak' => oak) }

    it 'adds the row and keeps the other rows' do
      sut.save('fig', 'f1', '/fig')

      expect(sut.read).to eq('oak' => oak, 'fig' => fig)
    end

    it 'keeps the flags of the row' do
      sut.save('fig', 'f1', '/fig', ['--model', 'opus'])

      expect(sut.read).to eq(
        'oak' => oak, 'fig' => fig.merge('flags' => ['--model', 'opus'])
      )
    end

    it 'keeps no flags key when there are no flags' do
      sut.save('fig', 'f1', '/fig', nil)

      expect(sut.read['fig']).not_to have_key('flags')
    end

    it 'creates the parent folder' do
      mock(FileUtils).mkdir_p(File.dirname(path))

      sut.save('fig', 'f1', '/fig')
    end
  end

  describe '#delete' do
    before { files[path] = JSON.generate('fig' => fig, 'oak' => oak) }

    it 'deletes only the named row' do
      sut.delete('fig')

      expect(sut.read).to eq('oak' => oak)
    end
  end

  describe '#rename' do
    before { files[path] = JSON.generate('fig' => fig, 'oak' => oak) }

    it 'changes the key of the renamed row and keeps its id and cwd' do
      sut.rename('fig' => 'wren')

      expect(sut.read).to eq('wren' => fig, 'oak' => oak)
    end

    context 'when there is no file' do
      before { files.clear }

      it 'writes nothing' do
        dont_allow(File).write
        sut.rename('fig' => 'wren')
      end
    end
  end
end
