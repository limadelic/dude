require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/sleep/seat'

describe Dude::Dudes::Sleep::Seat do
  include RR::DSL

  let(:sut) { described_class.new(path) }
  let(:path) { '/fixture/silos.json' }
  let(:temp) { "#{path}.tmp" }
  let(:data) do
    {
      'silos' => { 'fig' => { 'id' => 'f1' }, 'oak' => { 'id' => 'o1' } },
      'doms' => {}
    }
  end
  let(:files) { { path => JSON.pretty_generate(data) } }

  before do
    stub(File).read do |file, _options = {}|
      files.fetch(file) { raise Errno::ENOENT, file }
    end
    stub(File).write { |file, content| files[file] = content }
    stub(File).rename { |from, to| files[to] = files.delete(from) }
    stub(FileUtils).mkdir_p
  end

  describe 'call' do
    it 'adds a solo row with the id when there is none' do
      sut.call('oak2', 'o2')
      expect(JSON.parse(files[path])['silos']['oak2']).to eq(
        'id' => 'o2', 'type' => 'solo'
      )
    end

    it 'keeps the row that is there' do
      sut.call('oak', 'other')
      expect(JSON.parse(files[path])['silos']['oak']).to eq('id' => 'o1')
    end

    it 'keeps the other rows as they were' do
      sut.call('oak2', 'o2')
      expect(JSON.parse(files[path])['silos'].keys).to eq(
        %w[fig oak oak2]
      )
    end

    it 'writes no row for a fork' do
      sut.call('oak ⑂ fig', 'o3')
      expect(JSON.parse(files[path])['silos'].keys).to eq(%w[fig oak])
    end

    it 'writes the dom of the live row' do
      doms = [{ 'name' => 'xvcd', 'path' => '/fixture/xvcd' }]
      row = { 'name' => 'oak2', 'cwd' => '/fixture/xvcd/x' }
      sut.call('oak2', 'o2', row, doms)
      expect(JSON.parse(files[path])['silos']['oak2']).to eq(
        'id' => 'o2', 'type' => 'solo', 'dom' => 'xvcd'
      )
    end
  end
end
