require_relative '../spec_helper'
require_relative '../../lib/dude/json_file'

describe Dude::JsonFile do
  include RR::DSL

  let(:sut) { described_class.new(path) }
  let(:path) { '/fixture/.claude/dude/off.json' }
  let(:temp) { "#{path}.tmp.#{$$}" }
  let(:data) { { 'a' => 1 } }
  let(:error) { JSON::ParserError }

  def read
    sut.read
  end

  describe '#read' do
    context 'when there is no file' do
      before { stub(File).exist?(path) { false } }

      it('reads a missing file as nil') { expect(sut.read).to be_nil }
    end

    context 'when the file has JSON' do
      before do
        stub(File).exist?(path) { true }
        stub(File).read(path, encoding: 'UTF-8') { JSON.generate(data) }
      end

      it('reads the parsed JSON of the file') { expect(sut.read).to eq(data) }
    end

    context 'when the file has null' do
      before do
        stub(File).exist?(path) { true }
        stub(File).read(path, encoding: 'UTF-8') { 'null' }
      end

      it('reads null as nil') { expect(sut.read).to be_nil }
    end

    context 'when the file is broken' do
      before do
        stub(File).exist?(path) { true }
        stub(File).read(path, encoding: 'UTF-8') { '{' }
      end

      it('raises on a broken file') { expect { read }.to raise_error(error) }
    end
  end

  describe '#write' do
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

      it('makes the folder, writes, then renames') { sut.write(data) }
    end
  end
end
