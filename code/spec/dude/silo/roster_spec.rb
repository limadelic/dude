require_relative '../../spec_helper'
require_relative '../../../lib/dude/silo/roster'

describe Dude::Silo::Roster do
  include RR::DSL

  let(:sut) { described_class.new(path) }
  let(:path) { '/fixture/silos.json' }
  let(:temp) { "#{path}.tmp" }
  let(:fig) { { 'id' => 'f1' } }
  let(:data) do
    {
      'silos' => { 'fig' => fig, 'oak' => { 'id' => 'o1' } },
      'doms' => { 'robin' => { 'label' => '🐦⑂' } }
    }
  end
  let(:locale) { Encoding::UTF_8 }
  let(:text) { JSON.pretty_generate(data) }
  let(:files) { { path => text } }
  let(:added) do
    silos = data['silos'].merge('otter' => { 'id' => 'ot1' })
    data.merge('silos' => silos)
  end
  let(:removed) do
    silos = data['silos'].merge('fig' => fig.merge('removed' => true))
    data.merge('silos' => silos)
  end

  before do
    stub(File).read do |file, options = {}|
      files.fetch(file).dup.force_encoding(options.fetch(:encoding, locale))
    end
    stub(File).write { |file, content| files[file] = content }
    stub(File).rename { |from, to| files[to] = files.delete(from) }
  end

  describe 'add' do
    it 'puts the new row last and keeps the other rows as they were' do
      sut.add('silos', 'otter', { 'id' => 'ot1' })
      expect(files[path]).to eq(JSON.pretty_generate(added))
    end

    it 'keeps a ⑂ name and an emoji as they are' do
      sut.add('doms', 'otter⑂🦦', { 'label' => '🦦⑂' })
      expect(files[path]).to include('"otter⑂🦦": {')
    end
  end

  describe 'remove' do
    it 'sets removed on the row' do
      sut.remove('silos', 'fig')
      expect(files[path]).to eq(JSON.pretty_generate(removed))
    end
  end

  describe 'restore' do
    let(:files) { { path => JSON.pretty_generate(removed) } }

    it 'takes removed off and gives back the first text' do
      sut.restore('silos', 'fig')
      expect(files[path]).to eq(text)
    end
  end

  describe 'move' do
    it 'sets the dom of the row and keeps its other keys' do
      sut.move('silos', 'fig', 'plum')
      expect(JSON.parse(files[path]).dig('silos', 'fig')).to eq(
        'id' => 'f1', 'dom' => 'plum'
      )
    end
  end

  describe 'read under a C locale' do
    let(:locale) { Encoding::US_ASCII }

    it 'reads the roster as UTF-8 and keeps the ⑂ and emoji' do
      sut.remove('doms', 'robin')
      expect(JSON.parse(files[path]).dig('doms', 'robin')).to eq(
        'label' => '🐦⑂', 'removed' => true
      )
    end
  end

  describe 'write' do
    it 'writes a temp file, then renames it over the roster' do
      mock(File).write(temp, anything) { |file, content| files[file] = content }
      mock(File).rename(temp, path) { files[path] = files.delete(temp) }
      sut.remove('silos', 'fig')
    end
  end
end
