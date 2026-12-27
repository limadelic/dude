require_relative '../../spec_helper'
require_relative '../../../lib/dude/job/state_file'

describe Dude::Job::StateFile do
  include RR::DSL

  let(:sut) { described_class.new(path) }
  let(:path) { '/fixture/jobs/fan/state.json' }
  let(:state) { { 'name' => 'fan', 'state' => 'working', 'cwd' => '/old' } }
  let(:changes) { { 'cwd' => '/new' } }
  let(:merged) { state.merge(changes) }
  let(:pretty) { JSON.pretty_generate(state) }
  let(:files) { { path => pretty } }

  before do
    stub(File).read { |file| files.fetch(file) }
    stub(File).write { |file, content| files[file] = content }
  end

  describe 'a pretty file' do
    it 'writes the merged fields, still pretty' do
      sut.merge(changes)
      expect(files[path]).to eq(JSON.pretty_generate(merged))
    end

    it 'keeps the other fields in their order' do
      sut.merge(changes)
      expect(JSON.parse(files[path]).keys).to eq(state.keys)
    end

    it 'keeps the old text in a .bak' do
      sut.merge(changes)
      expect(files["#{path}.bak"]).to eq(pretty)
    end
  end

  describe 'a one-line file' do
    before { files[path] = JSON.generate(state) }

    it 'writes the merged fields, still one line' do
      sut.merge(changes)
      expect(files[path]).to eq(JSON.generate(merged))
    end
  end

  describe 'a file with a newline at the end' do
    before { files[path] = "#{pretty}\n" }

    it 'writes the merged fields with the newline' do
      sut.merge(changes)
      expect(files[path]).to eq("#{JSON.pretty_generate(merged)}\n")
    end
  end

  describe 'a one-line file with a newline at the end' do
    before { files[path] = "#{JSON.generate(state)}\n" }

    it 'writes the merged fields in one line with the newline' do
      sut.merge(changes)
      expect(files[path]).to eq("#{JSON.generate(merged)}\n")
    end
  end

  describe 'nothing changes' do
    let(:changes) { { 'cwd' => '/old' } }

    it 'writes no file' do
      dont_allow(File).write
      sut.merge(changes)
    end
  end

  describe 'remove' do
    let(:state) do
      { 'name' => 'fan', 'color' => 'red', 'resumeSessionId' => nil }
    end

    it 'takes the key out, keeps the other fields' do
      sut.remove('color')
      expect(files[path]).to eq(
        JSON.pretty_generate({ 'name' => 'fan', 'resumeSessionId' => nil })
      )
    end

    it 'keeps the other null fields' do
      sut.remove('color')
      expect(JSON.parse(files[path])).to include('resumeSessionId' => nil)
    end

    context 'when the key is not in the file' do
      let(:state) { { 'name' => 'fan', 'resumeSessionId' => nil } }

      it 'writes no file' do
        dont_allow(File).write
        sut.remove('color')
      end
    end
  end

  describe 'a move of a job with a color' do
    let(:state) { { 'name' => 'otter', 'color' => 'orange', 'cwd' => '/old' } }
    let(:saved) { JSON.parse(files[path]) }

    before { sut.merge(changes) }

    it('keeps the color') { expect(saved).to include('color' => 'orange') }
  end
end
