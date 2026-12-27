require_relative '../../spec_helper'
require 'dude/settings/settings_file'
require 'tmpdir'

describe Dude::Settings::SettingsFile do
  around do |example|
    Dir.mktmpdir do |dir|
      @dir = File.realpath(dir)
      example.run
    end
  end

  let(:path) { File.join(@dir, 'settings.json') }
  let(:sut) { described_class.new(path) }

  describe '#read' do
    it 'is an empty object when there is no file' do
      expect(sut.read).to eq({})
    end

    it 'is nil when the file is not valid JSON' do
      File.write(path, '{ "a": ')
      expect(sut.read).to be_nil
    end

    context 'with a file that is not valid JSON' do
      before { File.write(path, '{ "a": ') }

      it('keeps bytes') do
        expect { sut.read }.not_to change { File.read(path) }
      end
    end

    it 'is nil when the JSON is not an object' do
      File.write(path, '[1, 2]')
      expect(sut.read).to be_nil
    end

    it 'keeps the keys in order' do
      File.write(path, '{"b": 1, "a": 2}')
      expect(sut.read.keys).to eq(%w[b a])
    end
  end

  describe '#write' do
    it 'makes the folder of the file when it is not there' do
      inside = File.join(@dir, 'none', 'settings.json')
      described_class.new(inside).write('theme' => 'dark')
      expect(described_class.new(inside).read).to eq('theme' => 'dark')
    end

    it 'writes two space JSON with a newline at the end' do
      sut.write('theme' => 'dark', 'env' => { 'A' => '1' })
      expect(File.read(path))
        .to eq(
          "{\n  \"theme\": \"dark\",\n  \"env\": {\n    \"A\": \"1\"\n  }\n}\n"
        )
    end

    it 'makes a new file readable as 0644' do
      sut.write('a' => 1)
      expect(File.stat(path).mode & 0o777).to eq(0o644)
    end

    it 'keeps the mode of an existing file' do
      File.write(path, '{}')
      File.chmod(0o600, path)
      sut.write('a' => 1)
      expect(File.stat(path).mode & 0o777).to eq(0o600)
    end

    it 'keeps a symlink and changes its target' do
      target = File.join(@dir, 'real.json')
      File.write(target, '{}')
      File.symlink(target, path)
      sut.write('a' => 1)
      expect(File.symlink?(path)).to be(true)
      expect(File.read(target)).to eq("{\n  \"a\": 1\n}\n")
    end

    it 'leaves no temp file behind' do
      sut.write('a' => 1)
      expect(Dir.children(@dir)).to eq(['settings.json'])
    end
  end
end
