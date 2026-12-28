require_relative '../spec_helper'
require_relative '../../lib/dude/files'

describe Dude::Files do
  include RR::DSL

  let(:sut) { described_class }
  let(:path) { '/fixture/.claude/dude/off.json' }
  let(:temp) { "#{path}.tmp.#{$$}" }
  let(:data) { { 'a' => 1 } }
  let(:error) { JSON::ParserError }

  describe '.json' do
    context 'when there is no file' do
      before do
        stub(File).read(path, encoding: 'UTF-8') { raise Errno::ENOENT }
      end

      it('reads a missing file as nil') { expect(sut.json(path)).to be_nil }
    end

    context 'when the file has JSON' do
      before do
        stub(File).read(path, encoding: 'UTF-8') { JSON.generate(data) }
      end

      it('reads the parsed file') { expect(sut.json(path)).to eq(data) }
    end

    context 'when the file has null' do
      before { stub(File).read(path, encoding: 'UTF-8') { 'null' } }

      it('reads null as nil') { expect(sut.json(path)).to be_nil }
    end

    context 'when the file is broken' do
      before { stub(File).read(path, encoding: 'UTF-8') { '{' } }

      it('raises') { expect { sut.json(path) }.to raise_error(error) }
    end
  end

  describe '.found' do
    context 'when the file has text' do
      before { stub(File).read(path) { 'text' } }

      it('reads the text of the file') { expect(sut.found(path)).to eq('text') }
    end

    context 'when there is no file' do
      before do
        stub(File).read(path) { raise Errno::ENOENT }
      end

      it('reads nothing') { expect(sut.found(path)).to be_nil }
    end

    context 'when the file cannot be read' do
      before do
        stub(File).read(path) { raise Errno::EACCES }
      end

      it('raises') { expect { sut.found(path) }.to raise_error(Errno::EACCES) }
    end
  end

  describe '.text' do
    context 'when the file has text' do
      before { stub(File).read(path) { 'text' } }

      it('reads the text of the file') { expect(sut.text(path)).to eq('text') }
    end

    context 'when there is no file' do
      before do
        stub(File).read(path) { raise Errno::ENOENT }
      end

      it('reads nothing') { expect(sut.text(path)).to be_nil }
    end

    context 'when the file cannot be read' do
      before do
        stub(File).read(path) { raise Errno::EACCES }
      end

      it('reads nothing') { expect(sut.text(path)).to be_nil }
    end
  end

  describe '.replace' do
    before do
      mock(File).write(temp, 'text').ordered
      mock(File).rename(temp, path).ordered
    end

    it('writes beside the file, then renames') { sut.replace(path, 'text') }
  end

  describe '.save' do
    before do
      stub(FileUtils).mkdir_p
      stub(File).write
      stub(File).rename
    end

    context 'the order' do
      before do
        mock(FileUtils).mkdir_p('/fixture/.claude/dude').ordered
        mock(File).write(temp, '{"a":1}').ordered
        mock(File).rename(temp, path).ordered
      end

      it('makes the folder, writes, then renames') { sut.save(path, data) }
    end
  end

  describe '.directory?' do
    before { mock(Dir).exist?('/fixture') { true } }

    it('asks Dir.exist?') { expect(sut.directory?('/fixture')).to be true }
  end

  describe '.mktmpdir' do
    before { mock(Dir).mktmpdir('claude') { 'folder' } }

    it('gives the temp folder') do
      expect(sut.mktmpdir('claude')).to eq('folder')
    end
  end

  describe '.tempfile' do
    before { mock(Tempfile).create('claude') { 'made' } }

    it('gives the temp file') { expect(sut.tempfile('claude')).to eq('made') }
  end

  describe '.find' do
    before { mock(Find).find('/fixture') { 'walk' } }

    it('gives the walk of Find') { expect(sut.find('/fixture')).to eq('walk') }
  end

  describe '.here' do
    before { mock(Pathname).pwd { 'here' } }

    it('is the working folder') { expect(sut.here).to eq('here') }
  end

  describe '.read' do
    before { mock(File).read('/fixture/a') { 'a' } }

    it('gives the call to File') { expect(sut.read('/fixture/a')).to eq('a') }
  end

  describe '.glob' do
    before { mock(Dir).glob('*') { [] } }

    it('gives the call to Dir') { expect(sut.glob('*')).to eq([]) }
  end

  describe '.mv' do
    before { mock(FileUtils).mv('/a', '/b') }

    it('gives the call to FileUtils') { sut.mv('/a', '/b') }
  end
end
