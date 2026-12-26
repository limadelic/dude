require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/roster'

describe Dude::Dudes::Roster do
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
    dudes = data['silos'].merge('otter' => { 'id' => 'ot1' })
    data.merge('silos' => dudes)
  end
  let(:removed) do
    dudes = data['silos'].merge('fig' => fig.merge('removed' => true))
    data.merge('silos' => dudes)
  end

  before do
    stub(File).read do |file, options = {}|
      text = files.fetch(file) { raise Errno::ENOENT, file }
      text.dup.force_encoding(options.fetch(:encoding, locale))
    end
    stub(File).write { |file, content| files[file] = content }
    stub(File).rename { |from, to| files[to] = files.delete(from) }
    stub(FileUtils).mkdir_p
  end

  describe 'Locals of the cores' do
    let(:regenerated) { [] }
    let(:locals) { Struct.new(:call).new(nil) }
    let(:data) do
      {
        'silos' => {
          'otter' => { 'id' => 'o1', 'type' => 'core' },
          'otter ⑂ dew' => {
            'id' => 'o2', 'fork' => 'dew', 'parent' => 'otter'
          },
          'oak' => { 'id' => 'o3' }
        },
        'doms' => {}
      }
    end

    before do
      stub(Dude::Local::Locals).new do |core, _dudes|
        regenerated << core
        locals
      end
    end

    it 'regenerates the core of a removed fork' do
      sut.remove('silos', 'otter ⑂ dew')
      expect(regenerated).to eq(['otter'])
    end

    context 'when a removed fork is restored' do
      let(:files) do
        fork = data['silos']['otter ⑂ dew'].merge('removed' => true)
        {
          path => JSON.pretty_generate(
            data.merge('silos' => data['silos'].merge('otter ⑂ dew' => fork))
          )
        }
      end

      it 'regenerates the core of a restored fork' do
        sut.restore('silos', 'otter ⑂ dew')
        expect(regenerated).to eq(['otter'])
      end
    end

    it 'regenerates nothing for a row with no core' do
      sut.remove('silos', 'oak')
      expect(regenerated).to eq([])
    end

    it 'regenerates the core of a renamed fork' do
      sut.rename({ 'otter ⑂ dew' => 'wren ⑂ dew' }, {})
      expect(regenerated).to eq(['otter'])
    end

    it 'regenerates the core of an added fork' do
      row = { 'id' => 'o3', 'fork' => 'fog', 'parent' => 'otter' }
      sut.add('silos', 'otter ⑂ fog', row)
      expect(regenerated).to eq(['otter'])
    end

    it 'regenerates nothing for an added row with no core' do
      sut.add('silos', 'elm', { 'id' => 'e1' })
      expect(regenerated).to eq([])
    end

    it 'regenerates the old and the new core when a fork changes its core' do
      sut.rename({ 'otter' => 'wren', 'otter ⑂ dew' => 'wren ⑂ dew' }, {})
      expect(regenerated).to eq(['otter', 'wren'])
    end

    it 'regenerates no core when a row is moved' do
      sut.move('silos', 'otter ⑂ dew', 'plum')
      expect(regenerated).to eq([])
    end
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

    context 'when there is no roster file and no folder for it' do
      let(:files) { {} }

      it 'writes the row, and the other group is there and empty' do
        sut.add('silos', 'otter', { 'id' => 'ot1' })
        expect(JSON.parse(files[path])).to eq(
          'doms' => {}, 'silos' => { 'otter' => { 'id' => 'ot1' } }
        )
      end

      it 'makes the folder of the roster before it writes' do
        mock(FileUtils).mkdir_p('/fixture')
        sut.add('silos', 'otter', { 'id' => 'ot1' })
      end
    end
  end

  describe 'remove' do
    it 'sets removed on the row' do
      sut.remove('silos', 'fig')
      expect(files[path]).to eq(JSON.pretty_generate(removed))
    end
  end

  describe 'drop' do
    it 'takes the row out of the group' do
      sut.drop('silos', 'fig')
      expect(JSON.parse(files[path])['silos'].keys).to eq(['oak'])
    end
  end

  describe 'drop of a row that is not there' do
    it 'writes nothing' do
      dont_allow(File).write
      sut.drop('silos', 'nobody')
    end
  end

  describe 'drop of the last row' do
    let(:only) { { 'silos' => { 'fig' => fig }, 'doms' => {} } }
    let(:files) { { path => JSON.pretty_generate(only) } }

    it 'moves the roster file away instead of writing an empty one' do
      mock(FileUtils).mv(path, anything)
      sut.drop('silos', 'fig')
    end
  end

  describe 'restore' do
    let(:files) { { path => JSON.pretty_generate(removed) } }

    it 'takes removed off and gives back the first text' do
      sut.restore('silos', 'fig')
      expect(files[path]).to eq(text)
    end

    context 'when the row is a solo with no home and no dom' do
      let(:data) do
        {
          'silos' => { 'wren' => { 'id' => 'w1', 'type' => 'solo' } },
          'doms' => {}
        }
      end
      let(:removed) do
        {
          'silos' => {
            'wren' => { 'id' => 'w1', 'type' => 'solo', 'removed' => true }
          },
          'doms' => {}
        }
      end

      it 'takes removed off and keeps the solo row as it was' do
        sut.restore('silos', 'wren')
        expect(JSON.parse(files[path])['silos']).to eq(
          'wren' => { 'id' => 'w1', 'type' => 'solo' }
        )
      end
    end
  end

  describe 'rehome' do
    it 'sets the home of the named row and keeps its other keys' do
      sut.rehome('silos', ['fig'], '/fixture/fig/new')
      expect(JSON.parse(files[path]).dig('silos', 'fig')).to eq(
        'id' => 'f1', 'home' => '/fixture/fig/new'
      )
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

  describe 'rename' do
    let(:data) do
      {
        'silos' => {
          'otter' => { 'id' => 'ot1', 'home' => '/homes/old' },
          'otter ⑂ dew' => {
            'id' => 'ot2', 'parent' => 'otter', 'fork' => 'dew',
            'home' => '/homes/old'
          },
          'fig' => {
            'id' => 'f1', 'parent' => 'otter', 'home' => '/homes/fig'
          },
          'oak' => { 'id' => 'o1' },
          'elm' => { 'id' => 'e1', 'parent' => 'otter', 'removed' => true }
        },
        'doms' => {
          'robin' => { 'label' => '🐦⑂', 'don' => 'otter' },
          'plum' => { 'label' => '🍑', 'don' => 'oak' },
          'dew' => { 'label' => '💧⑂' }
        }
      }
    end
    let(:names) { { 'otter' => 'wren', 'otter ⑂ dew' => 'wren ⑂ dew' } }
    let(:homes) { {} }
    let(:renamed) { JSON.parse(files[path]) }

    it 'gives a row that off made the new name' do
      sut.rename({ 'oak' => 'bark' }, {})
      expect(renamed.dig('silos', 'bark')).to eq('id' => 'o1')
      expect(renamed['silos']).not_to have_key('oak')
    end

    it 'keeps the place of each renamed dude' do
      sut.rename(names, homes)
      expect(renamed['silos'].keys).to eq(
        ['wren', 'wren ⑂ dew', 'fig', 'oak', 'elm']
      )
    end

    it 'changes the parent of a fork to the new name' do
      sut.rename(names, homes)
      expect(renamed.dig('silos', 'wren ⑂ dew', 'parent')).to eq('wren')
    end

    it 'keeps the fork of a renamed fork that keeps its name' do
      sut.rename(names, homes)
      expect(renamed.dig('silos', 'wren ⑂ dew', 'fork')).to eq('dew')
    end

    it 'gives a fork renamed alone the text after its mark' do
      sut.rename({ 'otter ⑂ dew' => 'wren ⑂ fog' }, homes)
      expect(renamed.dig('silos', 'wren ⑂ fog', 'fork')).to eq('fog')
    end

    it 'gives a fork renamed alone with no mark its whole new name' do
      sut.rename({ 'otter ⑂ dew' => 'fog' }, homes)
      expect(renamed.dig('silos', 'fog', 'fork')).to eq('fog')
    end

    it 'does not add a fork to a renamed row without one' do
      sut.rename({ 'oak' => 'ash' }, homes)
      expect(renamed.dig('silos', 'ash')).to eq('id' => 'o1')
    end

    it 'changes the home in a second row with the same home' do
      sut.rename(names, '/homes/old' => '/homes/new')
      expect(renamed.dig('silos', 'wren ⑂ dew', 'home')).to eq('/homes/new')
    end

    it 'keeps the home of a row whose home is not renamed' do
      sut.rename(names, '/homes/old' => '/homes/new')
      expect(renamed.dig('silos', 'fig', 'home')).to eq('/homes/fig')
    end

    it 'changes the don of a dom to the new name' do
      sut.rename(names, homes)
      expect(renamed.dig('doms', 'robin', 'don')).to eq('wren')
    end

    it 'keeps the don of a dom whose don is not renamed' do
      sut.rename(names, homes)
      expect(renamed.dig('doms', 'plum', 'don')).to eq('oak')
    end

    it 'does not add a parent or home to a dude without one' do
      sut.rename(names, '/homes/old' => '/homes/new')
      expect(renamed.dig('silos', 'oak')).to eq('id' => 'o1')
    end

    it 'does not add a don to a dom without one' do
      sut.rename(names, homes)
      expect(renamed.dig('doms', 'dew')).to eq('label' => '💧⑂')
    end

    it 'gives a removed row the new parent and keeps it removed' do
      sut.rename(names, homes)
      expect(renamed.dig('silos', 'elm')).to eq(
        'id' => 'e1', 'parent' => 'wren', 'removed' => true
      )
    end

    it 'keeps a ⑂ name and an emoji as they are' do
      sut.rename(names, homes)
      expect(files[path]).to include('"label": "🐦⑂"')
    end

    it 'changes nothing for a live fork with no roster row' do
      sut.rename({ 'otter ⑂ ghost' => 'wren ⑂ ghost' }, homes)
      expect(files[path]).to eq(text)
    end
  end
end
