require_relative '../spec_helper'
require 'dude/bar_state'
require 'tmpdir'

describe Dude::BarState do
  around do |example|
    Dir.mktmpdir do |dir|
      @dir = File.realpath(dir)
      example.run
    end
  end

  let(:path) { File.join(@dir, 'dude', 'bar.json') }
  let(:sut) { described_class.new(path) }

  def write(text)
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, text)
  end

  it 'has the five pieces in order' do
    expect(sut.names).to eq(%w[context pomo usage models account])
  end

  it 'has every piece on with no file' do
    expect(sut.states.values).to all(be(true))
    expect(sut.enabled).to eq(sut.names)
  end

  it 'is valid with no file' do
    expect(sut.valid?).to be(true)
  end

  describe '#set' do
    it 'writes a piece that is off as pretty JSON with a newline' do
      sut.set('models', false)
      expect(File.read(path)).to eq(
        "{\n  \"pieces\": {\n    \"models\": false\n  }\n}\n"
      )
    end

    it 'makes the folder when it is not there' do
      sut.set('models', false)
      expect(File.exist?(path)).to be(true)
    end

    it 'writes nothing for a piece that is on already' do
      sut.set('pomo', true)
      expect(File.exist?(path)).to be(false)
    end

    it 'removes the name and the file when the last piece is on again' do
      sut.set('models', false)
      sut.set('models', true)
      expect(File.exist?(path)).to be(false)
    end

    it 'keeps the other pieces and the keys it does not know' do
      write('{"pieces": {"sort": ["a"], "pomo": false}, "other": 1}')
      sut.set('models', false)
      expect(JSON.parse(File.read(path))).to eq(
        'pieces' => { 'sort' => ['a'], 'pomo' => false, 'models' => false },
        'other' => 1
      )
    end

    it 'keeps the other keys when the last piece is on again' do
      write('{"pieces": {"models": false}, "other": 1}')
      sut.set('models', true)
      expect(JSON.parse(File.read(path))).to eq('other' => 1)
    end
  end

  describe '#states' do
    it 'is off only for the pieces that are false in the file' do
      write('{"pieces": {"models": false, "pomo": true}}')
      expect(sut.states).to eq(
        'context' => true, 'pomo' => true, 'usage' => true,
        'models' => false, 'account' => true
      )
    end

    it 'is all on when the file is not valid JSON' do
      write('{ "pieces":')
      expect(sut.states.values).to all(be(true))
    end

    it 'is all on when the file is not an object' do
      write('[1, 2]')
      expect(sut.states.values).to all(be(true))
    end

    it 'is all on when pieces is not an object' do
      write('{"pieces": [false]}')
      expect(sut.states.values).to all(be(true))
    end
  end

  describe '#enabled' do
    it 'lists the pieces that are on in order' do
      write('{"pieces": {"context": false, "models": false}}')
      expect(sut.enabled).to eq(%w[pomo usage account])
    end
  end

  describe '#valid?' do
    it 'is false when the file is not valid JSON' do
      write('{ "pieces":')
      expect(sut.valid?).to be(false)
    end

    it 'is false when the file is not an object' do
      write('[1, 2]')
      expect(sut.valid?).to be(false)
    end
  end
end
