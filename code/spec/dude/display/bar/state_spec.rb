require_relative '../../../spec_helper'
require 'dude/display/bar/state'
require 'tmpdir'

describe Dude::Display::Bar::State do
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

  it 'has pomo and account off and the rest on with no file' do
    expect(sut.states)
      .to eq(
        'context' => true, 'pomo' => false, 'usage' => true,
        'models' => true, 'account' => false
      )
    expect(sut.enabled).to eq(%w[context usage models])
  end

  it 'is valid with no file' do
    expect(sut.valid?).to be(true)
  end

  describe '#set' do
    it 'writes a piece that is off as pretty JSON with a newline' do
      sut.set('models', false)
      expect(File.read(path))
        .to eq(
          "{\n  \"pieces\": {\n    \"models\": false\n  }\n}\n"
        )
    end

    it 'makes the folder when it is not there' do
      sut.set('models', false)
      expect(File.exist?(path)).to be(true)
    end

    it 'writes nothing for a piece that is on already' do
      sut.set('context', true)
      expect(File.exist?(path)).to be(false)
    end

    it 'writes a piece that is off by default as on' do
      sut.set('pomo', true)
      expect(File.read(path))
        .to eq(
          "{\n  \"pieces\": {\n    \"pomo\": true\n  }\n}\n"
        )
    end

    it 'removes the name and the file when a piece is off by default again' do
      sut.set('pomo', true)
      sut.set('pomo', false)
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
      expect(JSON.parse(File.read(path)))
        .to eq(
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
      expect(sut.states)
        .to eq(
          'context' => true, 'pomo' => true, 'usage' => true,
          'models' => false, 'account' => false
        )
    end

    it 'is the defaults when the file is not valid JSON' do
      write('{ "pieces":')
      expect(sut.states)
        .to eq(
          'context' => true, 'pomo' => false, 'usage' => true,
          'models' => true, 'account' => false
        )
    end

    it 'is the defaults when the file is not an object' do
      write('[1, 2]')
      expect(sut.states)
        .to eq(
          'context' => true, 'pomo' => false, 'usage' => true,
          'models' => true, 'account' => false
        )
    end

    it 'is the defaults when pieces is not an object' do
      write('{"pieces": [false]}')
      expect(sut.states)
        .to eq(
          'context' => true, 'pomo' => false, 'usage' => true,
          'models' => true, 'account' => false
        )
    end
  end

  describe '#enabled' do
    it 'lists the pieces that are on in order' do
      write('{"pieces": {"context": false, "pomo": true, "models": false}}')
      expect(sut.enabled).to eq(%w[pomo usage])
    end

    it 'lists the pieces that are on in the stored order' do
      write('{"order": ["models", "usage"]}')
      expect(sut.enabled).to eq(%w[models usage context])
    end
  end

  describe '#names' do
    it 'has the stored order and the names it leaves out at the end' do
      write('{"order": ["models", "nope", "models", 3, "usage"]}')
      expect(sut.names).to eq(%w[models usage context pomo account])
    end

    it 'is the default order when the stored order is not a list' do
      write('{"order": "models"}')
      expect(sut.names).to eq(%w[context pomo usage models account])
    end
  end

  describe '#sort' do
    it 'puts the named pieces first and writes the order' do
      sut.sort(%w[models usage])
      expect(JSON.parse(File.read(path)))
        .to eq(
          'order' => %w[models usage context pomo account]
        )
    end

    it 'counts a name given twice once' do
      sut.sort(%w[models models])
      expect(sut.names).to eq(%w[models context pomo usage account])
    end

    it 'takes the order out with no names' do
      sut.sort(%w[models])
      sut.sort([])
      expect(File.exist?(path)).to be(false)
    end

    it 'writes no file when the order is the default' do
      sut.sort(%w[context pomo usage models account])
      expect(File.exist?(path)).to be(false)
    end

    it 'keeps the pieces when the order goes' do
      write('{"pieces": {"models": false}, "order": ["usage"]}')
      sut.sort([])
      expect(JSON.parse(File.read(path)))
        .to eq(
          'pieces' => { 'models' => false }
        )
    end
  end

  describe '#forget' do
    it 'removes the file' do
      sut.set('models', false)
      sut.forget
      expect(File.exist?(path)).to be(false)
    end

    it 'removes a file that is not valid JSON' do
      write('{ "pieces":')
      sut.forget
      expect(File.exist?(path)).to be(false)
    end

    it 'has no error with no file' do
      expect { sut.forget }.not_to raise_error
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
